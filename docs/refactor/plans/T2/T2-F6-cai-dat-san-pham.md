# T2-F6 Cài đặt sản phẩm (SP-14…20) — Implementation Plan

> Phase: 10-8 (Theme 2 về Flutter) · Trạng thái: Plan ✅ (H1…H4 người dùng chốt 2026-12-08; review plan R1–R7 sửa xong 2026-12-08, R5 = a; người dùng duyệt 2026-12-08) | Làm ✅ (chờ người dùng chạy `tools/db_check.sh catalog_th02` cho Task 1) | Review ✅ 2026-12-10
> **Điều kiện bắt đầu: T2-F5 Làm ✅.** Dùng lại của plan trước: F1 `isWideLayout`, `StoreShell._unboundedPrefixes`, cách báo lỗi tải "câu + Thử lại" (F1 Q11); F2 `rootNavigatorKey`, `ProductSubroutePage` (+ `ProductSubrouteScope.maybeOf`, F2 Q2), `ProductRouteDialog`, cách sửa tên người làm (F2 Q23); F3 `ProductFormDialog` + `ProductFormDialogFooter` (F3 Q3), `ProductLeaveGuard` + `GoRoute.onExit` (F3 Q20, Q22), `UnsavedChangesConfirmSheet` đã rẽ `isWideLayout` (F3 Q21); F4 `ProductSubroutePage.hideWhenCovered` (F4 Q4), sheet xác nhận rẽ `isWideLayout` / `VSheetDialog` không tiêu đề (F4 Q26), `parseMarginInput` (F4). Số dòng code Flutter trong plan là code **trước F1** (lúc viết); chỗ F1…F5 dời thì gọi theo tên.
> Tài liệu: PLAN.md mục 10-8 dòng "Theme 2 (TH-02)"; TH-02 US-06.4, US-06.5, EP-07 (US-07.1…07.5), BR-35…37, BR-40…48, mục 5.12, 5.13; CHECKLIST SP-14…20; README prototype "Hiện trạng Flutter — đợt 4" điểm 88–112.

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking. **Không có bước commit** (AGENTS.md): xong mỗi task liệt kê file đã sửa ở mục Kết quả. **Lệnh DB người dùng tự chạy** — agent đưa lệnh, chờ kết quả.

**Goal:** Khu Cài đặt sản phẩm thành một khu có shell riêng trong `StoreShell` (route đã nằm trong `StoreShell`; web có thanh bên). Web (≥ 840): trang hai cột — trái "Sản phẩm" + 2 mục, phải mở nội dung mục (SP-18 khung giá cửa hàng / SP-15 bảng nhóm / SP-16 chi tiết nhóm); tạo / sửa nhóm, tạo / sửa trường, sửa khung giá, lịch sử là hộp thoại **giữ route** trên trang. iPhone: các màn đã chốt 2026-12-03 (khối dòng, hai phần Đang dùng / Tạm tắt, ô kiểu dữ liệu, cụm − [n %] +, lịch sử theo tháng). Sửa kèm: **sửa trường "Tuỳ chọn" xoá giá trị của mọi sản phẩm** (mất dữ liệu), mở bằng link / tải lại trang thì mất cubit / mất khung giá, lỗi tải rơi vào trạng thái "chưa có", tải thêm lỗi xoá danh sách, người làm hiện 8 ký tự UUID, chữ tiếng Anh, toast lặp, sắp xếp nhóm khi tách hai phần.

**Architecture:** Mọi route `/more/product-settings*` thành con của một `ShellRoute(ProductSettingsAreaShell)` nằm trong `StoreShell`, cạnh `UsersAreaShell`. Shell cấp **một** `CustomFieldConfigCubit` và **một** `StorePriceRuleSettingsCubit` (tải một lần), nghe lỗi thao tác để toast **một chỗ**; rộng → `ProductSettingsWide(nav, right: child)`, hẹp → `child`. Route trang (index, `store-price-rule`, `custom-fields`, `custom-fields/:groupId`) rẽ `isWideLayout` → thân web (`*WebBody`) / trang iPhone. Route hộp thoại (`upsert-group`, `:groupId/edit`, `:groupId/upsert-field`, `store-price-rule/edit`, `store-price-rule/history`) là con của trang nằm dưới nó, `parentNavigatorKey: rootNavigatorKey`, dựng bằng `ProductSubroutePage` (rộng: hộp thoại trên trang; hẹp: trang toàn màn). Hàm thuần (nhãn kiểu, chip thuộc tính, chữ tỷ lệ, giá ví dụ, nhóm tháng, sắp xếp) ở `logic/product_settings_view.dart`. Migration sửa `upsert_custom_field` (giữ tuỳ chọn theo `option_id`) và `get_store_price_rule_change_history` (tên người làm).

**Tech Stack:** Flutter 3.44.8, flutter_bloc, go_router 17.5.0, `c45_design_system` 1.10.0; Postgres (Supabase) migration.

**Spec:** thiết kế "Theme 2 về Flutter" duyệt trong chat 2026-12-07 (chép ở T2-F1 mục "Thiết kế đã duyệt": F6 = SP-14…20; "Cài đặt sản phẩm: `/more/product-settings/*` vào trong `StoreShell` ngoài nhánh tab (như `/more/users`); web trang 2 cột + hộp thoại"; màn con web là hộp thoại giữ route). Nguồn hình: web `app/settings-web.js` + nhánh `settings` / `store-rule` / `cf-groups` / `cf-group` / `upsert-group` / `upsert-field` / `store-rule-edit` / `store-rule-history` của `app/main.js` (≥ 840 sau Q30); iPhone nhánh "iPhone (chốt … 2026-12-03)" của `app/settings.js`; CSS `styles/t2.css` (thư mục `specs/themes/theme-02/03.design/prototype/html/`).

## Global Constraints

- Như T2-F1…F5. Giữ `Key`: `btn_unsaved_stay`, `btn_unsaved_leave`, `btn_store_price_rule_confirm_cancel`, `btn_store_price_rule_confirm_save`, `btn_deactivate_field_cancel`, `btn_deactivate_field_confirm`, `btn_deactivate_group_cancel`, `btn_deactivate_group_confirm`. Mới: `settings_nav_<0|1>` (dòng cột trái web), `btn_settings_back` (← cột trái 840–1023), `btn_add_group` (web "Thêm nhóm" / iPhone +), `btn_init_template`, `btn_edit_group` (web "Sửa nhóm" / iPhone ⋮), `btn_add_field` (web "Thêm trường" / iPhone "+ Thêm trường" / nút trong khung rỗng — **một** nút mỗi trạng thái), `group_row_<groupId>`, `field_row_<fieldId>`, `field_type_<type>` (ô kiểu iPhone), `prop_<required|searchable|filterable|list>` (chip web / công tắc iPhone), `btn_add_option`, `option_row_<i>`, `btn_edit_store_rule`, `btn_store_rule_history`, `input_list_markup`, `input_floor_markup`, `btn_list_markup_inc` / `_dec`, `btn_floor_markup_inc` / `_dec`, `btn_settings_retry`.
- Chữ giữ nguyên trừ điều ghi ở Quyết định. Giữ chữ ký RPC; migration theo PLAN.md mục quy tắc migration: "**Sửa thẳng trong migration gốc, không tạo migration mới chỉ để ghi đè cái cũ.** Áp dụng cho mọi plan từ nay, cho tới khi Prod chạy thật (P10)." (như F1 Q5) — sửa file chứa định nghĩa mới nhất: `upsert_custom_field` ở `20260712009_catalog_patch_custom_field_type_change_guard.sql`, `get_store_price_rule_change_history` ở `20260709022_catalog_store_price_rule_change_history.sql`, `configure_custom_field_attributes` ở `20260709013_catalog_custom_fields.sql` (Q18, R6). Lệnh DB (`tools/db_check.sh`) người dùng tự chạy. Hệ quả (PLAN.md): Dev không tự nhận file đã áp sửa lại — cần `supabase db reset --linked` trên Dev (người dùng quyết, hỏi trước). Ba hàm sửa đều `language plpgsql` (thân kiểm lúc chạy) ⇒ `20260709022` gọi `iam._member_display_name` (tạo ở `20261105001`, chạy sau) không làm hỏng `db reset`; dòng `-- Depends on` chỉ để người đọc (như F2 Q23).
- Không đổi màu / font Mosaic. Màu `context.vColors` / `VColors.*`, khoảng cách `VSpacing`, bo `VRadius`, chữ `VTypography`; giá trị không có token ghi số kèm comment `// t2.css:<dòng>`.
- Không sửa `c45_design_system`. Widget mới trong `features/catalog/presentation/`; không import `presentation/` của feature khác (`more/` chỉ đổi đường dẫn, Q2).
- Chỉ chạy test liệt kê ở từng task; **không** `flutter test` toàn app. `cd apps/erp && dart run tool/check_feature_imports.dart` không thêm vi phạm.

## Quyết định

| # | Quyết định | Lý do |
|---|---|---|
| Q1 | **Route trong `StoreShell`**: xoá 8 route `/more/product-settings*` (`app_router.dart:1042-1119` — đã nằm trong `routes:` của `ShellRoute(StoreShell)` (danh sách đóng ở dòng 1183), chỉ thụt lề sai). Thay bằng, cũng trong `routes:` của `ShellRoute(StoreShell)` (cạnh `ShellRoute(UsersAreaShell)`, `app_router.dart:719`), một `ShellRoute(builder: (c, s, child) => ProductSettingsAreaShell(child: child), routes: [GoRoute('/more/product-settings', name: 'more.product-settings', routes: [GoRoute('store-price-rule', name: '…store-price-rule', routes: [GoRoute('edit', parentNavigatorKey: rootNavigatorKey, pageBuilder: ProductSubroutePage(maxWidth: 600, …)), GoRoute('history', parentNavigatorKey: rootNavigatorKey, pageBuilder: ProductSubroutePage(maxWidth: 760, …))]), GoRoute('custom-fields', name: '…custom-fields', routes: [GoRoute('upsert-group', parentNavigatorKey: rootNavigatorKey, onExit: ProductLeaveGuard.onExit, redirect: <có ?groupId=x → '/more/product-settings/custom-fields/x/edit'>, pageBuilder: ProductSubroutePage(maxWidth: 600, UpsertCustomFieldGroupPage())), GoRoute(':groupId', name: '…custom-fields.detail', routes: [GoRoute('edit', name: '…custom-fields.edit-group', parentNavigatorKey: rootNavigatorKey, onExit: ProductLeaveGuard.onExit, pageBuilder: ProductSubroutePage(maxWidth: 600, UpsertCustomFieldGroupPage(groupId))), GoRoute('upsert-field', parentNavigatorKey: rootNavigatorKey, onExit: ProductLeaveGuard.onExit, pageBuilder: ProductSubroutePage(maxWidth: 600, UpsertCustomFieldPage(groupId, fieldId: query)))])])])])`. `upsert-group` khai báo **trước** `:groupId`. Tên route cũ giữ; mới `more.product-settings.custom-fields.edit-group`. Bỏ mọi `state.extra` (cubit, rule). Cây route này đặt trong hàm `List<RouteBase> productSettingsRoutes()` (`app_router.dart`) để `catalog_e2e_harness.dart` dùng lại, không chép tay (review R1) | Thiết kế đã duyệt (như `/more/users`); hộp thoại phải nằm trên đúng trang của nó — sửa nhóm cũ `upsert-group?groupId=` nằm trên danh sách nhóm, tải lại trang web sẽ thấy sai trang dưới hộp |
| Q2 | **Đi vào khu**: `system_settings_page.dart:73` giữ `push` trên hẹp, rộng → `go` (như `/more/users`). `StoreShell._unboundedPrefixes` thêm `'/more/product-settings'` (trang hai cột tự trải đủ ngang ở ≥ 1024, không bó 1120). Thanh bên sáng "Quản lý" (giữ — `more_entries.dart:128` đã có tiền tố) | Prototype `renderShell({ location: '/more/product-settings', inShell, tabBar: false })` |
| Q3 | **Cubit dùng chung cho khu + hộp thoại.** Route hộp thoại (Q1) nằm trên `rootNavigatorKey` ⇒ trang của nó là **anh em** của trang StoreShell, **không** nằm dưới builder của `ShellRoute` ⇒ `BlocProvider` đặt trong shell **không** tới được hộp (đọc sẽ `ProviderNotFoundException`, cả 2 khổ vì hẹp `ProductSubroutePage` cũng lên root). F2…F4 không gặp vì trang hộp của chúng tự tạo cubit. Mới: `ProductSettingsCubits` (`pages/settings/product_settings_cubits.dart`) — giữ **đếm tham chiếu**: `acquire()` tạo `CustomFieldConfigCubit(repository: getIt<CustomFieldRepository>())..loadGroups()` và `StorePriceRuleSettingsCubit(getIt<ProductPriceRepository>())..loadRule()` khi chưa có, tăng đếm; `release()` giảm, về 0 thì `close()` cả hai và bỏ. Một thể hiện duy nhất tạo cùng router (`final productSettingsCubits = ProductSettingsCubits();` cạnh `rootNavigatorKey`); `acquire()` lấy repository qua `getIt` **lúc gọi** ⇒ test đăng ký repository giả vào `getIt` như các test router khác (`appRouter` là `final` toàn cục, không tiêm thể hiện riêng được); `@visibleForTesting void reset()` (đóng 2 cubit, đếm về 0) gọi ở `tearDown` để test sau không dính cubit cũ (review R3). Widget `ProductSettingsCubitsScope({required child})` (Stateful: `acquire` ở `initState`, `release` ở `dispose`, cấp `MultiBlocProvider` bằng `BlocProvider.value`) bọc **cả** thân của `ProductSettingsAreaShell` **lẫn** `child` của mọi `pageBuilder` hộp thoại trong khu. Route hộp luôn là con của route trang trong khu ⇒ khi hộp mở thì shell đang giữ một tham chiếu ⇒ cùng cubit, rời khu (đếm 0) thì đóng. **`ProductSettingsAreaShell`** (`pages/settings/product_settings_area_shell.dart`, tham số `child`): `ProductSettingsCubitsScope` + `BlocListener<CustomFieldConfigCubit>` `listenWhen: actionError đổi và != null` → `VToast` danger "Lỗi" + câu, rồi `clearActionError()` — **toast lỗi thao tác chỉ ở đây** (bỏ `BlocConsumer` toast ở 4 trang cũ: trang chồng nhau đang toast cùng lỗi 2–3 lần). `isWideLayout(context)` → `ProductSettingsWide(activeIndex: settingsNavIndexOf(GoRouterState.of(context).uri.path), child: child)`; hẹp → `child` | Một nguồn dữ liệu cho mọi trang + hộp của khu; mở thẳng link không còn mất cubit |
| Q4 | **`ProductSettingsWide`** (← `settingsWebPage`, `.t2st*`): `LayoutBuilder`; `compact = maxWidth < 1000` (`// t2.css:1587`). `Row`: cột trái `SizedBox(width: compact ? 248 : 300)` nền `surface`, viền phải 1 `borderDefault`, đệm `compact ? 16/12 : 24/16`, `Column` khe 4: đầu = [`showBack` → `IconButton` 40 (`btn_settings_back`, `VIcons.arrowBack` 22 `textPrimary`, tooltip "Quay lại", lề trái −4) + khe 4] "Sản phẩm" 28/40 w700 `letterSpacing −0.5` `textPrimary` (đệm 0/8/12 khi không có ←); 2 dòng (`settings_nav_<i>`): `InkWell` bo `VRadius.button` đệm 10/12 khe 12 canh trên, hover `VColors.neutral50`, đang chọn nền `surfaceBrand` + `Semantics(selected: true)`; ô icon 36 bo `VRadius.input` nền `background` (chọn: `surface`) icon 18 `textSecondary` (chọn: `primary`); chữ: tên `bodyDefault` 14/22 w600 `textPrimary` (chọn: `textBrand`), mô tả `bodySmall` 13/20 w500 `textSecondary`. Mục: [`tag`, "Giá sàn & Giá niêm yết", "Cấu hình khung giá cửa hàng dùng làm mặc định khi định giá sản phẩm"] → `go('/more/product-settings/store-price-rule')`; [`listView`, "Nhóm & trường thông tin", "Cấu hình các nhóm và trường thông tin bổ sung cho sản phẩm"] → `go('/more/product-settings/custom-fields')`; chạm mục đang chọn mà đang ở trang con (chi tiết nhóm) → vẫn `go` về trang mục. `showBack = MediaQuery.sizeOf(context).width < VBreakpoints.desktop` (1024: không thanh bên; route ngoài nhánh tab nên không có thanh dưới) → `go('/more/settings')`. Cột phải `Expanded(child)` nền `background`; `ProductSettingsLayout` (InheritedWidget `compact`) cho thân web đọc | `settings-web.js:13-19`, `t2.css:963-978, 1580-1595`; ảnh `proto-settings__default-1280/900` |
| Q5 | `settingsNavIndexOf(String path)` = `path.startsWith('/more/product-settings/custom-fields') ? 1 : 0`. Route trang rẽ khuôn: index + `store-price-rule` → rộng `StorePriceRuleWebBody()`, hẹp index = `ProductSettingsPage()`, `store-price-rule` = `StorePriceRuleSettingsPage()`; `custom-fields` → `CustomFieldGroupsWebBody()` / `CustomFieldGroupsPage()`; `:groupId` → `CustomFieldGroupDetailWebBody(groupId)` / `CustomFieldGroupDetailPage(groupId)`. Kéo cửa sổ qua 840 đổi widget trang (không có chữ đang gõ ở các trang này; cubit ở shell nên không tải lại) | Prototype: web index mở luôn SP-18 (mục 0) |
| Q6 | **SP-14 iPhone** (← `settingsPage`, `.t2sx*`): `VPageScaffold(title: 'Cài đặt sản phẩm')` (đổi từ "Sản phẩm" — trùng danh sách sản phẩm, README 90), nút ‹ mặc định. Thân `ListView` đệm 16: một khối viền 1 `borderDefault` bo `VRadius.card` nền `surface` cắt góc; 2 dòng `InkWell` cao tối thiểu 64 đệm 10/8/10/14 khe 12: ô 36 bo 10 nền `surfaceBrand` icon 18 `textBrand`; cột khe 2: tên 15 w600 `textPrimary`, mô tả `caption` 12/17 `textSecondary`; `chevronRight` 18 `textMuted`. Gạch giữa 2 dòng từ trái 62. Chữ: "Giá sàn & Giá niêm yết" / "Khung giá mặc định khi định giá sản phẩm"; "Nhóm & trường thông tin" / "Thông tin bổ sung cho sản phẩm". Chạm → `push` | `settings.js:36-43`, `t2.css:1390-1398`; ảnh `proto-settings__default-390` |
| Q7 | **SP-15 web** `CustomFieldGroupsWebBody` (← `groupsWebBody`, `.t2gr*`): `ListView` đệm 24/32/32 (compact 24/24/32). Đầu cao tối thiểu 40 lề dưới 4: "Nhóm & trường thông tin" 22/32 w700 `letterSpacing −0.3` + (đã tải, có nhóm) `VButton.secondary` "Thêm nhóm" icon `add` cao 40 (`btn_add_group`) → `push('…/custom-fields/upsert-group')`. Câu `bodySmall` 13/20 w500 `textSecondary` icon `info` 16 lề dưới 16: "Thứ tự nhóm và trường sẽ hiển thị tương ứng trong màn hình sản phẩm. Kéo ⠿ để sắp xếp." (⠿ = `WidgetSpan(VIcon(gripVertical, 14))`). Bảng: viền bo `VRadius.card` nền `surface` cắt góc; hàng đầu cao 36 nền `VColors.neutral50` chữ `caption` 12/18 w600 `textSecondary` ["", "Nhóm", "Trường", "Trạng thái", ""]; dòng (`group_row_<id>`) cao tối thiểu 56 đệm ngang 12, cột `28 · 1fr · 200 · 120 · 24` khe 12 (compact `28 · 1fr · 150 · 104 · 24`), gạch trên giữa dòng, hover `neutral50`, chạm → `go('…/custom-fields/<id>')`: tay kéo (`gripVertical` 18 `textMuted`, Q9) · [emoji 18 khe 10 tên `bodyDefault` 14/22 w600 (tạm tắt: `textSecondary`)] · "n trường • m bắt buộc" `bodySmall` 13/20 w500 `textSecondary` · `VBadge(isSmall, 'Đang dùng' success / 'Tạm tắt' neutral)` · `chevronRight` 18 `textMuted`. Thứ tự hiển thị `orderedForDisplay` (đang dùng trước, theo `sortOrder`) | `settings-web.js:22-34`, `t2.css:979-1004`; ảnh `proto-cf-groups__*-1280`, `-900` |
| Q8 | **SP-15 iPhone** `CustomFieldGroupsPage` (← `groupsPage`, `.t2gx*`): `VPageScaffold(title: 'Nhóm & trường thông tin', actions: [IconButton(add, primary, tooltip 'Thêm nhóm', btn_add_group)])`. Thân `CustomScrollView` đệm 16: "Đang dùng (n)" 13 w700 `textSecondary` lề 0/4/8; khối dòng (viền bo 12 `surface`) — dòng cao tối thiểu 64 đệm 10/8/10/14 khe 12: tay kéo 18 `textMuted` · [tên 15 w600 + "n trường · m bắt buộc" 12/17 `textSecondary`, khe 2] · `chevronRight` 18 `textMuted`; câu "Thứ tự ở đây là thứ tự hiện trong hồ sơ sản phẩm. Giữ ⠿ và kéo để sắp xếp." 12/17 `textMuted` lề 8/4/20 (thay banner vàng, README 97); có nhóm tạm tắt → "Tạm tắt (n)" + khối dòng nền `VColors.neutral50`, đệm trái 16, **không** tay kéo, tên `Opacity(0.6)` | `settings.js:59-73`, `t2.css:1399-1413`; ảnh `proto-cf-groups__loaded-390` |
| Q9 | **Sắp xếp** (US-07.4): chỉ dòng **đang dùng** kéo được, cả 2 khổ. iPhone: `SliverReorderableList` riêng cho phần Đang dùng (tay kéo = `ReorderableDragStartListener`); web: `ReorderableListView.builder(buildDefaultDragHandles: false, shrinkWrap)` trong thẻ bảng, dòng tạm tắt vẽ tay kéo như prototype nhưng **không** `ReorderableDragStartListener` và `onReorder` kẹp `newIndex ≤ số đang dùng` (người dùng chốt H2). **Sửa kèm — sắp xếp khi tách hai phần**: `CustomFieldConfigCubit.reorderGroups(List<String> orderedIds)` nhận thứ tự **của nhóm đang dùng**, tự nối nhóm tạm tắt theo thứ tự hiện có (hàm thuần `mergeActiveOrder(all, activeIds)`); hiện tại cubit trả sớm khi `orderedIds.length != groups.length` ⇒ kéo trong phần "Đang dùng" (thiếu nhóm tạm tắt) **không làm gì**. Tương tự `reorderFields(groupId, activeFieldIds)` | Thấy khi viết plan |
| Q10 | **SP-15 trạng thái**: đang tải lần đầu → web: đầu (không nút) + `Padding(64/24, Center(CircularProgressIndicator 36))`; iPhone: vòng giữa. Rỗng → icon `inbox` 64 `textMuted` · khe 16 · "Chưa có nhóm thông tin nào" `bodyDefault` 14/22 w500 `textSecondary` · khe 16 · `VButton` "Tạo mẫu mặc định" (`btn_init_template`, vòng khi `isSaving`) → `initializeTemplate()`. **Sửa kèm — lỗi tải**: hiện lỗi tải có `groups` rỗng rơi vào trạng thái rỗng + nút "Tạo mẫu mặc định" (bấm khi mạng lỗi tạo mẫu trên dữ liệu chưa thấy) và toast; mới: `CustomFieldConfigState.loadError` → thân "Lỗi: <câu>" `bodyDefault` `danger` canh giữa + khe 16 + `VButton.secondary` "Thử lại" (`btn_settings_retry`) → `loadGroups()`; không quyền (`AppException.isNoPermission`) → không nút; không toast (như F1 Q11). Có dữ liệu cũ mà tải lại lỗi → giữ bảng + toast (lỗi thao tác) | README 96; TH-02 5.12 |
| Q11 | **`CustomFieldConfigState`** đổi: `bool loaded` (đã tải xong ít nhất một lần), `bool isLoading`, `List<CustomFieldGroupConfigDto> groups`, `String? loadError`, `bool loadErrorRetryable`, `String? actionError` (lỗi lưu / sắp xếp / tạo mẫu — shell toast), `bool isSaving`; bỏ `error`. `clearActionError()`. `loadGroups()` giữ `groups` cũ khi tải lại (không xoá bảng), lỗi lần đầu → `loadError`, lỗi khi đã có → `actionError`. `upsertGroup` / `upsertField` trả `String?` lỗi (null = thành công) thay `bool`, **không** đặt `actionError` (trang tự toast trên hộp / trang đang mở — một lần) | Q3, Q10 |
| Q12 | **SP-16 chi tiết web** `CustomFieldGroupDetailWebBody(groupId)` (← `groupDetailWebBody`, `.t2gd*`): `ListView` đệm như Q7. Đường dẫn: `TextButton` cao 32 đệm 0/8/0/4 bo `VRadius.button` icon `chevronLeft` 16 khe 4 "Nhóm & trường thông tin" `bodySmall` w600 `textBrand`, hover `successBg`, lề −8/0/8/−8 → `go('…/custom-fields')`. Đầu (lề dưới 20, khe 14, canh giữa): ô emoji 48 bo `VRadius.r12` nền `surfaceBrand` emoji 24; cột: tên 22/32 w700 `letterSpacing −0.3` 1 dòng `ellipsis` + hàng khe 8 lề trên 2 [nhãn trạng thái (← `.t2-pill`: đệm 2/8 bo pill `bodySmall` 13/20 w600 không xuống dòng; đang dùng nền `successBg` chữ `primary`, tạm tắt nền `background` chữ `textMuted`), "n trường • m bắt buộc" `bodySmall` w500 `textSecondary`]; nút `VButton.secondary` cao 40 khe 8: "Sửa nhóm" (`edit`, `btn_edit_group`) → `push('…/<id>/edit')`, "Thêm trường" (`add`, `btn_add_field`) → `push('…/<id>/upsert-field')`. "TRƯỜNG THÔNG TIN" (← `.t2-caps`: `bodySmall` 13/20 w700 `textSecondary`) lề dưới 8. Bảng như Q7, cột `28 · 1fr · 120 · 1.3fr · 96 · 24`; compact `28 · 1fr · 104 · 88 · 24` **ẩn cột Thuộc tính**; hàng đầu ["", "Tên trường", "Kiểu", "Thuộc tính", "", ""]; dòng (`field_row_<id>`): tay kéo · [tên 14/22 w600 + " *" `danger` khi bắt buộc] · `customFieldTypeLabel` `bodySmall` w500 `textSecondary` · chip thuộc tính (← `.t2gd-flags em`: đệm 1/8 viền `borderDefault` bo pill nền `background` `caption` 12/18 w500 `textSecondary`, `Wrap` khe 4; không có → "—" `textMuted`) · [tạm tắt: `VBadge(isSmall, 'Tạm tắt', neutral)`] · `chevronRight` → `push('…/<id>/upsert-field?fieldId=<fid>')`. Rỗng (← `.t2gd-empty`): khung viền bo 12 nền `surface` đệm 40/16, cột khe 8: ô 56 bo 12 nền `successBg` icon `checkList` 28 `primary` lề dưới 8, "Chưa có trường nào" 14/20 w700, "Thêm trường đầu tiên cho nhóm này." `bodySmall` w500 `textSecondary` — **không** nút trong khung (nút "Thêm trường" ở đầu là lối duy nhất trên web). Chưa tải → vòng; tải xong không thấy nhóm → "Không tìm thấy nhóm" + đường dẫn về | `settings-web.js:37-53`, `t2.css:1005-1026, 1592-1595`; ảnh `proto-cf-group__*-1280`, `-900` |
| Q13 | **SP-16 chi tiết iPhone** `CustomFieldGroupDetailPage(groupId)` (← `groupDetailPage`, `.t2fx*`): `VPageScaffold(title: <tên nhóm>, actions: [IconButton(moreVert, tooltip 'Sửa nhóm', btn_edit_group) → push edit])` (giữ ⋮ như prototype chốt). Thân đệm 16/16/32: thẻ tóm tắt (lề dưới 20, đệm 12/14, viền bo 12 `surface`, khe 12): ô emoji 44 bo 10 nền `VColors.neutral50` emoji 22 · [tên 15 w600 + "n trường · m bắt buộc" 12/17 `textSecondary`] · nhãn (đệm 2/8 bo pill `caption` w600; đang dùng `successBg` / `success`, tạm tắt `VColors.neutral150` / `textSecondary`). Hàng cao tối thiểu 40 lề dưới 4: "Trường thông tin (n)" 13 w700 `textSecondary` lề ngang 4 | có trường → `TextButton` cao 40 đệm 0/6 icon `add` 16 khe 4 "Thêm trường" `bodySmall` w600 `textBrand` (`btn_add_field`). Khối dòng như Q8: tay kéo (chỉ đang dùng) · [tên 15 w600 + " *" `danger`; "Kiểu · thuộc tính" (`customFieldMetaShort`) 12/17 `textSecondary`, khe 3] · [tạm tắt: "Tạm tắt" `caption` w600 `textMuted`] · `chevronRight`; dòng tạm tắt nền `neutral50`, đệm trái 16, tên mờ 0.6. Câu "Giữ ⠿ và kéo để đổi thứ tự hiện trong hồ sơ sản phẩm." 12 `textMuted` lề 8/4/0. Rỗng: khung trắng (← `.t2-fieldempty`: ô `successBg` icon `checkList` 32, khe 16, "Chưa có trường nào" `headingH4`, khe 8, câu, khe 24) + `VButton` "Thêm trường thông tin" icon `add` (`btn_add_field`) — **một** lối thêm (README 99) | `settings.js:93-110`, `t2.css:1414-1437`; ảnh `proto-cf-group__*-390` |
| Q14 | **Hàm thuần** `logic/product_settings_view.dart`: `String customFieldTypeLabel(CustomFieldType t)` → `text` "Văn bản", `number` "Số", `singleSelect` "Tuỳ chọn", `boolean` "Có / không", `date` "Ngày" (**một bộ tên** cho bảng web, ô chọn web, ô kiểu iPhone, dòng phụ iPhone — bỏ "Text" / "Single select" / "Ngày tháng" / "Bật/Tắt", README 91; prototype sửa Q30). `List<String> customFieldFlags(f)` = ["Bắt buộc"?, "Tìm kiếm"?, "Lọc"?, "Hiển thị"?]. `String customFieldMetaShort(f)` = [loại, "Tìm kiếm"?, "Lọc"?, "Hiện ở danh sách"?].join(' · '). `String groupCountText(g, {required String sep})` = "n trường<sep>m bắt buộc" (web " • ", iPhone " · "). `List<T> orderedForDisplay` (đang dùng trước, theo `sortOrder`). `List<String> mergeActiveOrder(...)` (Q9). `bool fieldSupportsSearch(t)` = text / singleSelect; `fieldSupportsFilter(t)` = singleSelect / boolean (BR-48). `String storeRulePercent(double ratio, {bool plus = false})` = `(ratio*100).toStringAsFixed(1)` + "%" (+ "+" khi `plus`). `String? storeRuleDelta(double? before, double after, {bool plus})` = "A → B" (null khi `before == null`). `double storeRuleExample(double base, double ratio)` = `(base * (1 + ratio)).roundToDouble()`. `String storeRuleHistoryMonth(DateTime at)` = "Tháng MM/yyyy" (giờ ICT như F2 `formatProductChangeHistoryDateTime`). `int settingsNavIndexOf(String path)` (Q5) | `settings.js:21-33, 88-91`, `settings-web.js:47` |
| Q15 | **Tạo / sửa nhóm** `UpsertCustomFieldGroupPage({String? groupId})`: State giữ controller tên (**không** ô Mô tả — Q32), emoji, `isActive`, `_hasChanges`; đọc nhóm từ `context.read<CustomFieldConfigCubit>()` (chưa tải → vòng; không thấy → "Không tìm thấy nhóm" + nút đóng). **Điền State một lần** (review R4 — mở thẳng link / tải lại trang): `initState` — cubit đã `loaded` thì điền ngay (tên, emoji, `isActive`); chưa thì `BlocListener` `listenWhen: (_, cur) => !_seeded && cur.loaded` điền rồi `_seeded = true` (hộp thường mở khi cubit đã tải xong ⇒ chỉ dùng listener thì không bao giờ điền). Q17, Q24 điền theo cùng cách. `ProductSubrouteScope.maybeOf(context)?.isDialog ?? false` rẽ khuôn **dưới** State (một State cho 2 khuôn, như F3 Q4). **Web** (← `upsertGroupWebBody` + `formDialog(cls 't2fd--600')`): `ProductFormDialog(title: 'Tạo nhóm thông tin' / 'Sửa nhóm thông tin', groups: [thân], footer: ProductFormDialogFooter(onCancel: _leave, onSave: _save, saveEnabled: _hasChanges && !saving, isLoading: saving))`; thân: hàng canh đáy khe 12 [cột khe 6: nhãn "Icon" (`VFieldLabel`), ô 56×44 viền 1 `borderInput` bo `VRadius.input` nền `surface` emoji 24 (chỉ hiện, `Semantics(label: 'Biểu tượng đang chọn')`)] + `Expanded` ô "Tên nhóm" (`VFieldLabel(isRequired)` + `VTextField` gợi ý "Nhập tên nhóm"); câu `bodySmall` `textSecondary` lề 8/0 "Icon sẽ hiển thị trên card nhóm ở màn hình chi tiết sản phẩm và tạo sản phẩm."; lưới: khung cao tối đa 112 cuộn, đệm 6 viền `borderDefault` bo `VRadius.input` lề dưới 16, `GridView` 10 cột khe 6 ô vuông bo `VRadius.input` emoji 18, hover `VColors.neutral150`, chọn viền 1 `primary` nền `surfaceBrand`; sửa: lề trên 16, hàng "Trạng thái hoạt động" `bodyDefault` w600 + `VSwitch`. **iPhone** (← `upsertGroupPage`, `.t2gq*`): `VPageScaffold(title, leading ← arrowBack → _leave, showBackButton: false, bottomBar: ProductFormBottomBar(…))`; thân `ListView` đệm 16 khe 20 giữa phần, mỗi phần cột khe 8: "Xem trước" (13 w700 `textSecondary` lề ngang 4) + thẻ (đệm 12/14 khe 12 bo 12 nền `surface`; viền **đứt** `borderDefault` khi tên trống, liền khi có tên — người dùng chốt H3; prototype vẽ đứt ở ca tạo, liền ở ca sửa): ô 44 bo 10 viền `borderBrand` nền `surfaceBrand` emoji 22 · [tên đang gõ (trống → "Tên nhóm" `textMuted`) 15 w600 + "n trường · m bắt buộc" 12 `textMuted`] — cập nhật theo chữ đang gõ; "Icon" + khối lưới 6 cột khe 8 đệm 12 viền bo 12 nền `surface`, ô cao 44 bo 10 viền `borderDefault` emoji 22, chọn viền **2** `primary` nền `surfaceBrand`; "Tên nhóm"; sửa: hàng "Trạng thái hoạt động" + `VSwitch`. Emoji: 30 cái giữ thứ tự `settings.js:114`. Tắt công tắc → `CustomFieldGroupDeactivateConfirmSheet.show` (rẽ `isWideLayout` như F4 Q26: rộng `VSheetDialog` không tiêu đề, hẹp `showVBottomSheet`; chữ "Nhóm đang có N trường (M bắt buộc)…" giữ) | `settings.js:118-145`, `settings-web.js:55-61`, `t2.css:1027-1038, 1438-1452, 549-554`; ảnh `proto-upsert-group__*` |
| Q16 | **Lưu nhóm**: tên trống → toast "Tên nhóm không được để trống" (giữ); `upsertGroup` trả `null` → toast success "Đã tạo nhóm" / "Đã cập nhật nhóm" + `pop`; tạo mới xong web ở lại danh sách (bảng tự có dòng mới); lỗi → toast danger câu từ `catalogErrorMessage` ("Tên nhóm đã tồn tại.") — ở lại hộp / trang. **Rời khi có thay đổi**: `PopScope(canPop: !_hasChanges || _leaving)` + `ProductLeaveGuard.register(_confirmLeave)` khi có thay đổi + `onExit` ở route (Back trình duyệt, F3 Q20/Q22) → `UnsavedChangesConfirmSheet.show` ("Thoát mà không lưu?" / "Ở lại" | "Thoát", giữ chữ — README 104 ghi khác Theme 3, **giữ** vì TH-02 US-07.2 FR-03) | TH-02 US-07.2 |
| Q17 | **Tạo / sửa trường** `UpsertCustomFieldPage({required groupId, String? fieldId})`: State như Q15 (controller tên, `CustomFieldType`, 4 cờ, `isActive`, danh sách tuỳ chọn `List<_OptionDraft{String? id; TextEditingController c; bool active}>`, controller "Nhóm" web tạo **một lần** trong `initState` — **sửa kèm**: `upsert_custom_field_page.dart:396` tạo `TextEditingController(text: group.name)` mỗi lần `build`, rò bộ nhớ như F5 Q20). **Web** (← nhánh `upsert-field` ≥ 840 của `main.js` + `upsertFieldParts`): `ProductFormDialog(title: 'Tạo trường thông tin' / 'Cấu hình trường', subtitle: <tên nhóm>, groups: [thân])`: "Tên trường" · khe 16 · "Kiểu dữ liệu" `VSelect` (nhãn `customFieldTypeLabel`; tắt khi `hasProductValues`) + khe 8 câu `bodySmall` `warning` (đã có dữ liệu: "Không đổi được kiểu dữ liệu do đã có dữ liệu."; sửa chưa có dữ liệu: "Thay đổi kiểu dữ liệu có thể ảnh hưởng đến tương thích dữ liệu cũ.") · khe 16 · "Nhóm" ô tắt · [Tuỳ chọn: khe 24, hàng "Tùy chọn" `bodySmall` w600 `textSecondary` \| `TextButton.icon(add 16, 'Thêm')` chữ `textBrand` (`btn_add_option`), khe 12, mỗi dòng (`option_row_<i>`, lề dưới 8): tay kéo 16 `textMuted` (kéo được, Q19) · khe 8 · `VTextField` "Nhập tên tùy chọn" · `IconButton(delete, danger, tooltip 'Xoá')`] · lề trên 24 "THUỘC TÍNH" (`.t2-caps`) + nhóm chip (← `propChips`, `.t2pp*`): `Wrap` khe 8 lề trên 12, chip cao 36 đệm 0/14/0/10 bo pill khe 6 `bodySmall` w600 — tắt: viền `borderStrong` nền `surface` chữ `textSecondary` icon `add` 16, hover viền `borderBrand` chữ `textPrimary`; bật: viền `borderBrand` nền `surfaceBrand` chữ `textBrand` icon `check` 16; `Semantics(toggled)`; dưới nhóm chip: danh sách chấm (lề 10/0/0 đệm trái 18, `bodySmall` 13/20 w500 `textSecondary`) câu `customFieldPropertyDescription` của **chip đang bật** · [sửa: lề trên 24 "TRẠNG THÁI" + khung (viền bo 12) dòng "Đang dùng" + `VSwitch`]. **iPhone** (← `upsertFieldPage`, `.t2fq*`): `VPageScaffold(title, leading ←, bottomBar: ProductFormBottomBar)`; `ListView` đệm 16 khe 20: câu "Trong nhóm " + **"<emoji> <tên nhóm>"** w600 `textPrimary` (`bodySmall` `textSecondary`, lề 0/4/−8 → dùng khe 12) thay ô "Nhóm"; phần tên; "Kiểu dữ liệu" (13 w700 `textSecondary`) + lưới 3 cột khe 8 — ô (`field_type_<t>`) đệm 10/4 bo 10 viền `borderDefault` nền `surface`, cột khe 4: ký hiệu (Aa / 123 / ☰ / ◐ / 📅) 15 w700 `textSecondary` + tên 13 w600 `textPrimary`; chọn: viền 2 `primary` nền `surfaceBrand` chữ + ký hiệu `textBrand`; khoá (`hasProductValues`): mọi ô `Opacity(0.5)` không chạm, ô đang chọn đậm 1 nền `neutral50` viền `borderStrong`; câu (khe 6, icon 15): khoá → `lock` "Không đổi được kiểu dữ liệu do đã có dữ liệu."; sửa chưa có dữ liệu → `info` "Đổi kiểu dữ liệu có thể ảnh hưởng dữ liệu đã nhập." 12/17 `warning`; [Tuỳ chọn như web]; "Thuộc tính" + khối dòng (cao tối thiểu 56 đệm 8/12/8/16 khe 12, gạch giữa): [tên 15 w600 + câu `customFieldPropertyDescription` 12/17 `textSecondary`] + `VSwitch` (`prop_<x>`); sửa: "Trạng thái" + khối 1 dòng "Đang dùng" + `VSwitch`. **Công tắc dùng `VSwitch`** ở cả khu (bỏ `Switch` Material tự cấu hình, README 101 — người dùng chốt H4) | `settings.js:149-209`, `main.js` nhánh `upsert-field`, `settings-web.js:63-69`, `t2.css:1039-1047, 1453-1475, 555-565`; ảnh `proto-upsert-field__*` |
| Q18 | **Thuộc tính trường** (BR-41, BR-48): "Cho phép tìm kiếm" chỉ hiện khi `fieldSupportsSearch` (Văn bản / Tuỳ chọn); "Cho phép lọc" khi `fieldSupportsFilter` (Tuỳ chọn / Có / không); đổi kiểu sang kiểu không hỗ trợ → tắt cờ đó (**sửa kèm** — hiện "Cho phép tìm kiếm" hiện cho mọi kiểu, bật cho Số / Ngày không có tác dụng). Câu giải thích (`customFieldPropertyDescription`, prototype `PROP_DESC`, thay "Tham gia tính readiness…" / "…giới hạn field." — README 91): Bắt buộc "Sản phẩm thiếu trường này sẽ chưa sẵn sàng bán."; Tìm kiếm "Tìm sản phẩm theo giá trị của trường."; Lọc "Lọc danh sách sản phẩm theo trường này."; Hiển thị "Hiện cạnh tên sản phẩm trong danh sách (giới hạn số trường).". Bật "Bắt buộc" → `showVConfirmDialog` (cả 2 khổ, giữ khuôn) "Bật bắt buộc cho trường" — câu mới "Sản phẩm chưa điền trường này sẽ chuyển sang "Thiếu dữ liệu". Dữ liệu hiện có không bị xoá." (bỏ "blocker readiness"), "Hủy" / "Xác nhận". Tắt "Đang dùng" → `CustomFieldDeactivateConfirmSheet.show` (rẽ như Q15). **Máy chủ** (review R6 — nghiệp vụ ở RPC): `configure_custom_field_attributes` (`20260709013_catalog_custom_fields.sql`, giữ chữ ký) ghi `is_searchable = coalesce(p_is_searchable, false) and field_type in ('text', 'singleSelect')`, `is_filterable = coalesce(p_is_filterable, false) and field_type in ('singleSelect', 'boolean')`; SQL test Ca 10d. Lưu trường gọi 2 RPC (`upsert_custom_field` rồi `configure_custom_field_attributes`) không cùng giao dịch — ghi nhận, không sửa ở F6 | TH-02 US-07.3 FR-03/FR-04 (sửa chữ ở Q31) |
| Q19 | **Tuỳ chọn** (US-07.3 FR-02): thêm → dòng mới **`id: null`** (bỏ `DateTime.now().millisecondsSinceEpoch.toString()` làm id — RPC ép `uuid` sẽ lỗi ở Q20), focus ô mới; kéo tay kéo đổi thứ tự (`ReorderableListView.builder(shrinkWrap, physics: never, buildDefaultDragHandles: false)`; hiện tay kéo vẽ mà không kéo được — **mặc định Claude chọn**: làm cho kéo được thay vì bỏ tay kéo); xoá dòng → bỏ khỏi danh sách (máy chủ tự tắt nếu đã có sản phẩm dùng, Q20). Lưu: tên trống → "Tên tùy chọn không được để trống", kiểu Tuỳ chọn không có dòng → "Cần có ít nhất 1 tùy chọn" (giữ toast); `sortOrder` = vị trí. Tuỳ chọn đã tắt (`isActive == false`, do máy chủ tắt khi xoá dòng đang dùng) **không hiện** trong danh sách sửa và được gửi lại nguyên (`is_active: false`) để không bị xoá | Thấy khi viết plan |
| Q20 | **Sửa kèm — sửa trường "Tuỳ chọn" xoá giá trị đã nhập của mọi sản phẩm (mất dữ liệu):** `upsert_custom_field` khi sửa chạy `delete from catalog.custom_field_options where field_id = v_field_id` rồi chèn lại tuỳ chọn **với id mới** (`20260712009…:145-146, 183-203`); `product_custom_field_values.value_option_id … on delete set null` (`20260709013…:124`) ⇒ **mỗi lần lưu trường kiểu Tuỳ chọn** (kể cả chỉ bật "Cho phép lọc" hay đổi "Đang dùng") mọi sản phẩm mất lựa chọn của trường đó; trường bắt buộc thì sản phẩm thành "Thiếu dữ liệu". Mới (sửa trong `20260712009`): bỏ câu `delete`; với mỗi phần tử `p_options`: có `option_id` (uuid) thuộc trường → `update` `label`, `sort_order`, `is_active`, `updated_at`; không có → `insert`; tuỳ chọn của trường **không** có trong `p_options`: có giá trị sản phẩm trỏ tới → `update is_active = false`, không → `delete`. `option_id` kiểm bằng regex uuid (`~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'`) **trước** khi ép `::uuid` (ép thẳng ném `invalid_text_representation` thô — review R7); không khớp / của trường khác → `raise exception 'validation_exception: Invalid option id.'`. Đổi kiểu khỏi Tuỳ chọn (chỉ được khi chưa có giá trị, BR-47) → xoá hết tuỳ chọn như cũ. Repository: `'option_id': _isUuid(o.optionId) ? o.optionId : null`. SQL test (cuối khối Ca 10 `catalog_th02.sql`): tạo trường Tuỳ chọn 2 lựa chọn, sản phẩm chọn lựa chọn 1, gọi `upsert_custom_field` gửi lại 2 lựa chọn (đổi nhãn lựa chọn 1) + `p_is_active => true` → `value_option_id` **giữ nguyên**, nhãn mới; gửi thiếu lựa chọn 1 → lựa chọn 1 `is_active = false`, giá trị sản phẩm còn; thiếu lựa chọn 2 (không ai dùng) → bị xoá | Thấy khi viết plan |
| Q21 | **SP-18 web** `StorePriceRuleWebBody` (← `storeRuleWebBody`, `.t2sr*`): `ListView` đệm 24/32/32 (compact 24/24/32). [Lỗi tải: banner (← `.t2-errbanner`: đệm 12 viền `danger` α .3 bo 12 nền `dangerBg`, icon `error` 18 `danger`, câu `bodySmall` w500 `danger` giãn, `TextButton` "Thử lại" 14 w600 `primary` — `btn_settings_retry`) lề dưới 16.] Đầu (khe 16 canh trên, lề dưới 24): cột [tiêu đề "Giá sàn & Giá niêm yết" 22/32 w700; câu `bodyDefault` 14/22 w500 `textSecondary` rộng tối đa ~68 ký tự (`ConstrainedBox(maxWidth: 560)`) lề trên 4: "Các đơn vị chọn **"Theo khung giá cửa hàng"** sẽ tự động áp dụng tỷ lệ dưới đây để tính Giá niêm yết và Giá sàn từ Giá cơ sở." (đậm w600 `textPrimary`)] + (không đang tải) `VButton.secondary` "Sửa" icon `edit` 16 cao 40 (`btn_edit_store_rule`) → `push('…/store-price-rule/edit')`. "CẤU HÌNH HIỆN TẠI" (`.t2-caps`) lề dưới 8; chưa cấu hình → câu `bodySmall` `textSecondary` lề dưới 12 "Chưa cấu hình khung giá cửa hàng. Nhấn Sửa để thiết lập tỷ lệ lãi và giá sàn."; 2 ô (`Row` khe 12, mỗi ô `Expanded`): đệm 16 viền bo 12 nền `surface`; hàng [ô icon 40 bo 12 nền `surfaceBrand` icon 20 `primary` (`trendingUp` / `trendingDown`), khe 12, cột: tên 14/22 w600, phụ `bodySmall` 13/20 w500 `textSecondary` ("Tỷ lệ lãi so với Giá cơ sở" / "Tỷ lệ sàn so với Giá cơ sở")] + khe 12 + số 28/40 w700 `letterSpacing −0.5` `textPrimary` số đều ("+28.0%" / "14.0%"; chưa có "—") — **giá sàn không tô đỏ** (README 105). Có khung → dải ví dụ (lề trên 12, đệm 12/16, viền **đứt** 1 `borderStrong` bo 12, khe 20): [Giá cơ sở / 80,000 đ] `arrowRight` 18 `textMuted` [Giá niêm yết / …] [Giá sàn / …] — nhãn `caption` 12/18 w600 `textSecondary`, số 16/24 w700 số đều (`storeRuleExample(80000, ratio)`). "Lưu ý" (lề trên 20): hàng icon `info` 16 khe 6 "Lưu ý" `bodySmall` w700 `textSecondary`; 2 chấm (lề trên 6 đệm trái 20, 13/22 w500 `textSecondary`, đậm w600 `textPrimary`): "Giá sẽ tự cập nhật cho các đơn vị chọn **"Theo khung giá cửa hàng"**." / "Không áp dụng cho đơn vị chọn **"Tự động riêng theo cấu hình"** hoặc **"Nhập thủ công"**.". Dòng "Lịch sử thay đổi" (lề trên 20, `InkWell` đệm 14/16 viền bo 12 nền `surface`, hover `neutral50`, khe 12; `btn_store_rule_history`): icon `history` 18 `primary` · [14/22 w600 "Lịch sử thay đổi" + 13/20 w500 `textSecondary` "Xem các thay đổi khung giá cửa hàng"] · `chevronRight` 18 `textMuted` → `push('…/store-price-rule/history')`. Đang tải lần đầu: đầu không nút "Sửa" + vòng 36 đệm 64/24 | `settings-web.js:70-89`, `t2.css:1048-1082, 600-602`; ảnh `proto-store-rule__*-1280`, `proto-settings__default-*` |
| Q22 | **SP-18 iPhone** `StorePriceRuleSettingsPage` (← `storeRulePage`, `.t2rx*`): `VPageScaffold(title: 'Giá sàn & Giá niêm yết')` ‹. `ListView` đệm 16 khe 12: [banner lỗi như Q21 lề dưới 4]; câu 13/20 `textSecondary` lề ngang 4 "Áp dụng cho mọi đơn vị chọn **"Theo khung giá cửa hàng"**, tính từ Giá cơ sở." (đậm w600 `textPrimary`); khối (viền bo 12 `surface` cắt góc): hàng 2 ô bằng nhau (gạch dọc giữa) đệm 16 khe 2: tên 13 w600 `textSecondary` · số 28/40 w700 `letterSpacing −0.5` số đều (niêm yết `textBrand`, sàn `textPrimary`; chưa có "—" `textMuted`) · "Tỷ lệ lãi" / "Tỷ lệ sàn" 12 `textMuted`; dải dưới (gạch trên, đệm 12/16/14, nền `neutral50`): có khung → "Ví dụ với Giá cơ sở **100,000 đ**" 12 `textSecondary` lề dưới 6 + 2 hàng (khe 4, 13): "Giá niêm yết" `textSecondary` \| tiền w600 `textPrimary` số đều (`storeRuleExample(100000, …)`); chưa có → "Chưa cấu hình khung giá cửa hàng. Nhấn Sửa để thiết lập tỷ lệ lãi và giá sàn." 12/17; `VButton` "Sửa khung giá" đầy ngang lề trên 4 (`btn_edit_store_rule`); câu 12/17 `textSecondary` lề 0/4/8 "Giá tự cập nhật khi đổi tỷ lệ. Không áp dụng cho đơn vị chọn "Tự động riêng theo cấu hình" hoặc "Nhập thủ công"."; khối 1 dòng như Q6: ô `history` · "Lịch sử thay đổi" + phụ (có khung và `updatedAt` → "Sửa gần nhất dd/MM/yyyy HH:mm" giờ ICT; không → "Xem các thay đổi khung giá cửa hàng") · › (`btn_store_rule_history`). Số tiền prototype dùng JetBrains Mono — Flutter dùng font Mosaic + `FontFeature.tabularFigures()` (lệch có chủ đích) | `settings.js:220-250`, `t2.css:1477-1499`; ảnh `proto-store-rule__*-390` |
| Q23 | **Sửa kèm — trạng thái khung giá cửa hàng**: `StorePriceRuleSettingsState` thành một lớp `{StoreRuleLoadStatus status (initial, loading, loaded, failure), StorePriceRuleDto? rule, String? loadError, bool loadErrorRetryable, bool isSaving}`. (a) Lỗi tải lần đầu hiện tại rơi vào `Error(previousRule: null)` → trang vẽ banner **và** "—" như chưa cấu hình + toast (README 107); mới: chưa có `rule` → chỉ banner + "Thử lại" (đầu web giữ, không nút "Sửa"; không khối số / lưu ý / lịch sử), có `rule` cũ → banner + nội dung cũ; **không toast** lỗi tải. (b) Lỗi **lưu** đang emit `Error` → trang SP-18 dưới hộp thoại hiện banner "lỗi tải"; mới: `saveRule(…)` trả `String?` (null = xong), `rule` giữ, chỉ hộp / trang sửa toast | Thấy khi viết plan |
| Q24 | **SP-19 sửa khung giá** `EditStorePriceRulePage()`: **sửa kèm — đọc khung từ cubit của shell**, không từ `state.extra` (mở thẳng `/edit` hoặc tải lại trang: `existingRule == null` ⇒ ô trống, `_hasChanges` luôn `true`, lưu ghi đè tỷ lệ cũ bằng số vừa gõ như lần đầu). Cubit đang tải → thân vòng; xong → điền controller **một lần** theo cách điền của Q15 (`initState` nếu đã `loaded`, không thì listener có cờ `_seeded` — review R4). Ô %: chấp nhận dấu `,` (bàn phím số iOS tiếng Việt chỉ có `,` — formatter cũ `^\d*\.?\d*` chặn), đọc bằng `parseMarginInput` (F4); ô hiển thị **dấu phẩy** (`toStringAsFixed(1).replaceAll('.', ',')` → "28,0"; ± ghi lại cùng dạng — người dùng chốt review R5 = a; số trên SP-18 / SP-20 giữ "+28.0%" như prototype); ± bước 0,1, kẹp ≥ 0. Kiểm (giữ câu): < 0 → "Giá trị phải lớn hơn hoặc bằng 0"; sàn > niêm yết → "Giá sàn không được lớn hơn giá niêm yết." dưới ô sàn. Lưu bật khi hợp lệ và có đổi. Lưu → `showStorePriceRuleSaveConfirmSheet` (rẽ `isWideLayout` như F4 Q26: rộng `VSheetDialog` không tiêu đề; chữ, nút "Hủy" / "Áp dụng" giữ) → `saveRule` → null: toast success "Đã cập nhật khung giá cửa hàng." + `pop` (SP-18 dưới đã có khung mới — cùng cubit, bỏ `loadRule()` sau khi về); lỗi: toast danger, ở lại | TH-02 US-06.4 FR-04…FR-06 |
| Q25 | **SP-19 web** (← `storeRuleEditWebBody` + `formDialog(title 'Chỉnh sửa khung giá', cls 't2fd--600')`): `ProductFormDialog(title: 'Chỉnh sửa khung giá', groups: [thân], footer)`: câu `info` 16 khe 8 `bodySmall` w500 `textSecondary` lề dưới 16 "Tỷ lệ dưới đây sẽ được áp dụng cho mọi đơn vị chọn **"Theo khung giá cửa hàng"**."; hàng 2 cột khe 16 canh trên — mỗi cột khe 6: nhãn (`VFieldLabel`) "Giá niêm yết (tỷ lệ lãi)" / "Giá sàn (tỷ lệ sàn)"; ô (`_PercentStepField`): cao 48 đệm trái 12 viền 1 `borderInput` (lỗi `danger`; focus `primary` + vòng 3 `successBg`) bo `VRadius.input` nền `surface` cắt góc, chữ 18 w600 số đều (`input_list_markup` / `input_floor_markup`), hậu tố "%" 14 w500 `textSecondary` đệm 0/10/0/4, cột 2 nút ▲ ▼ rộng 32 (gạch trái `borderDefault`, gạch giữa, icon `chevronUp` / `chevronDown` 14 `textSecondary`, hover `neutral150`; tooltip "Tăng 0,1" / "Giảm 0,1"); dưới: "Tính theo % trên Giá cơ sở" `caption` 12/18 w500 `textSecondary` **một lần** (README 108), lỗi thay bằng câu `danger`. Khung xem trước (lề trên 20, đệm 16, viền **đứt** `borderStrong` bo 12): "XEM TRƯỚC VỚI VÍ DỤ" (`.t2-caps`), "Giá cơ sở (ví dụ)" (`VFieldLabel`) + `VMoneyField` cao 44 rộng tối đa 260 hậu tố "đ" lề 12/0, 2 hàng (khe 8/16): "Giá niêm yết (dự kiến)" / "Giá sàn (dự kiến)" 14/22 w500 `textSecondary` \| tiền 14/22 w700 `textPrimary` canh phải số đều — **sàn không đỏ** (README 105) | `settings-web.js:91-104`, `t2.css:1083-1106`; ảnh `proto-store-rule-edit__*-1280`, `-900` |
| Q26 | **SP-19 iPhone** (← `storeRuleEditPage`, `.t2re*` phần iPhone): `VPageScaffold(title: 'Chỉnh sửa khung giá', bottomBar: ProductFormBottomBar(saveEnabled))`; `ListView` đệm 16 khe 12: câu 13/20 `textSecondary` "Áp dụng cho mọi đơn vị chọn **"Theo khung giá cửa hàng"**. Tính theo % trên Giá cơ sở."; khối 2 dòng (viền bo 12 `surface`, gạch giữa) đệm 12/12/12/14: hàng cao tối thiểu 48 khe 10: [tên 15 w600 + "Tỷ lệ lãi" / "Tỷ lệ sàn" 12/17 `textSecondary`] · cụm khe 6: nút − (44×44 viền `borderStrong` bo `VRadius.input` nền `surface` icon `minus` 18; `btn_<list|floor>_markup_dec`), ô (82×44 viền `borderInput` bo 8, focus `primary` + vòng `successBg`; `TextField` rộng 46 canh phải 17 w700 số đều + "%" 14 w600 `textSecondary` khe 2; lỗi: viền + chữ `danger`), nút + (`add`); lỗi → câu 13/20 `danger` lề trên 8 dưới hàng. "Xem trước với ví dụ" 13 w700 `textSecondary` lề 8/4/−4; thẻ đệm 16 viền bo 12: "Giá cơ sở (ví dụ)" 14 w600 lề dưới 8 + `VMoneyField` hậu tố "đ"; 2 hàng (lề trên 12, khe 8, 14): nhãn `textSecondary` \| tiền w600 (niêm yết `textBrand`, sàn `textPrimary`) số đều | `settings.js:252-275`, `t2.css:1501-1527`; ảnh `proto-store-rule-edit__*-390` |
| Q27 | **SP-20 lịch sử** `StorePriceRuleChangeHistoryPage()` (cubit riêng, tạo ở trang — giữ): **web** (← `ruleHistoryDialog`, `.t2rh-dlg`, `.t2rh-*` phần web): `ProductRouteDialog(title: 'Lịch sử thay đổi', body)` (rộng 760 do route, Q1); thân đệm 20/24/24, chiều cao tối thiểu 0 cuộn: câu `info` (như Q25) "Lịch sử chỉ ghi nhận các thay đổi khung giá cửa hàng."; bảng (viền bo 12 `surface` cắt góc): hàng đầu cao 36 nền `neutral50` ["Thời gian", "Giá niêm yết" (phải), "Giá sàn" (phải), "Người làm"] `caption` 12/18 w600 `textSecondary`; dòng cao tối thiểu 60 đệm 8/16 cột `1.3fr · 1fr · 1fr · 100` khe 16: [thời gian "yyyy-MM-dd HH:mm" (ICT) 14/22 w600 số đều + khe 8 + "Hiện tại" (đệm 1/8 bo pill nền `surfaceBrand` `caption` w600 `textBrand`) khi `isCurrent`] · cột phải: tỷ lệ mới 14/22 w700 ("+28.0%" / "14.0%") + "A → B" 12/18 w500 `textSecondary` khi có trước · người làm 13/20 w500 `textSecondary`. **iPhone** (← `ruleHistoryPage`, `.t2rh*` phần iPhone): `VPageScaffold(title: 'Lịch sử thay đổi')`; `ListView` đệm 16 khe 12: theo tháng (`storeRuleHistoryMonth`), mỗi tháng: tiêu đề 13 w700 `textSecondary` lề 8/4/−4 (đầu tiên lề trên 0) + khối dòng (viền bo 12 `surface`, gạch giữa) đệm 12/14 khe 14 canh trên: cột 72 khe 2 [ngày "dd/MM" 15 w700 số đều; giờ "HH:mm" 12 `textSecondary`; "Hiện tại" (lề trên 6, đệm 2/8 bo pill `successBg` `caption` w600 `success`)] · cột khe 3: 2 hàng 14 (nhãn 64 "Niêm yết" / "Sàn" `textSecondary` khe 8, giá trị w600 số đều không xuống dòng: "+25.0% → +28.0%" / "12.0% → 14.0%", lần đầu chỉ giá mới) + "Bởi: <tên>" 12 `textMuted` lề trên 2; cuối: "Chỉ ghi nhận các thay đổi khung giá cửa hàng." 12/17 `textSecondary` lề 4/4/0. **Trạng thái (2 khổ)**: đang tải → vòng giữa; rỗng → icon `history` 48 `textMuted` · khe 16 · "Chưa có lịch sử thay đổi" (web có câu thông tin ở trên); **lỗi tải → câu + "Thử lại"** (`btn_settings_retry` → `load()`; **sửa kèm** — hiện chỉ một dòng chữ, README 96, như F2 Q25); tải thêm: cuộn gần cuối → `loadMore()`, vòng ở cuối | `settings-web.js:106-126`, `settings.js:280-320`, `t2.css:1107-1123, 1529-1545`; ảnh `proto-store-rule-history__*` |
| Q28 | **Sửa kèm — lịch sử khung giá cửa hàng**: (a) `loadMore` lỗi emit `Error` ⇒ **xoá cả danh sách** đã tải, thay bằng một dòng lỗi; mới: giữ `Loaded` cũ + `loadMoreError` → trang toast danger "Không tải thêm được" + câu rồi `clearLoadMoreError()` (như F1 Q12, F2 Q26). (b) chặn tải trùng: `loadMore` bỏ qua khi đang tải (cờ `_loadingMore` — `NotificationListener` gọi liên tục khi cuộn gần cuối). (c) **Người làm hiện tên** (TH-02 US-06.5 AC-01 "người thực hiện hiện tên, không hiện UUID"): `get_store_price_rule_change_history` (`20260709022…:202`) đổi `left(h.actor_id::text, 8)` → `coalesce(iam._member_display_name(h.actor_id), left(h.actor_id::text, 8))` (`_member_display_name` đã trả "Không rõ" khi không thấy ⇒ nhánh `left(…)` chỉ phòng hờ) + dòng `-- Depends on: 20261105001_iam_member_display_name` đầu file (như F2 Q23); SQL test: lưu khung bằng thành viên có tên → `actor_display_name` = tên | TH-02 US-06.5 |
| Q29 | Bỏ: `store_price_rule_change_history_entry_card.dart` (thay bằng dòng mới), `BlocConsumer` toast ở 4 trang (Q3), `extension labelVi` (thay `customFieldTypeLabel`), `Switch` Material tự cấu hình, `StorePriceRuleSettingsInitial/Loading/Loaded/Saving/Saved/Error` (Q23; `Saved` không nơi nào emit), banner vàng ở SP-15 / SP-20. Giữ: `ProductFormBottomBar`, `UnsavedChangesConfirmSheet`, 3 sheet xác nhận (đổi cách mở theo F4 Q26) | Thay bằng khuôn mới |
| Q30 | **Sửa prototype 2026-12-08 khi viết plan** (web đã chốt — **báo người dùng**): `main.js` 5 nhánh Cài đặt web dùng `WIDE` (840) thay `DESKTOP` (1024), `renderShell({ location: '/more/product-settings', inShell: true, tabBar: false })`; `settingsWebPage(active, right, back)` — 840–1023 có nút ← trước "Sản phẩm" (`.t2st-navhead`, `.t2st-back`); CSS `t2.css:1580-1595` (trang < 1000: cột trái 248, cột phải đệm 24, bảng nhóm cột "Trường" 150, bảng trường ẩn "Thuộc tính"; nhãn "Đang dùng" không xuống dòng); `settings-web.js` cột Kiểu dùng `FIELD_TYPE_VI` (bỏ "Text" / "Single select"); `settings.js` `TYPE_SELECT` cùng tên với `FIELD_TYPE_VI`, `propItems` dùng `PROP_DESC` và "Cho phép tìm kiếm" chỉ Văn bản / Tuỳ chọn (BR-48), dữ liệu "Hàm lượng (mg)" (Số) bỏ Tìm kiếm, câu hộp "Bật bắt buộc" mới, lịch sử khung giá người làm là tên ("Lan Anh", "Minh Tuấn"); ghi chú 5 ca trong `cases.js`; test `t2.test.mjs` thêm "T2-F6 (2026-12-08)…" — `node --test tests/t2.test.mjs` xanh (15 ca); chụp lại 28 ca × 2 khổ + 6 ảnh 900, 0 lỗi | Thống nhất 840 (F1…F5); Q14, Q18, Q28 |
| Q31 | Tài liệu: TH-02 US-07.3 FR-01 kiểu "Văn bản, Số, Ngày, Có / không, Tuỳ chọn"; FR-03 câu giải thích Q18 (bỏ "…giới hạn field."), "Cho phép tìm kiếm" chỉ Văn bản / Tuỳ chọn; FR-04 câu mới Q18; US-06.5 AC-01 ghi "đã sửa T2-F6"; 5.12 SP-14 "Cài đặt sản phẩm" (iPhone) / trang hai cột (web), SP-16 tên kiểu, "Không tìm thấy nhóm"; 5.12 / 5.13 thêm "lỗi tải: câu + Thử lại" (SP-15, SP-18, SP-20); BR-40 tên kiểu; US-07.2 FR-01, US-07.3 FR-01, 5.12 SP-16 / SP-17 bỏ "Mô tả (tuỳ chọn)" + thêm KI-29 "Ô Mô tả nhóm / trường không được lưu — Bỏ" (Q32). CHECKLIST SP-14…20 ghi "T2-F6". README prototype đợt 4 điểm 88–112 ghi "đã sửa T2-F6" các điểm 88, 90 (SP-14), 91, 92 (web giữ VBadge / pill như prototype), 96, 97, 99, 101, 102, 105, 107, 108, 111 | Tài liệu khớp code |
| Q32 | **Bỏ ô "Mô tả (tuỳ chọn)"** ở tạo / sửa nhóm và trường (người dùng chốt H1 = A, 2026-12-08): ô có ở Flutter + prototype + TH-02 nhưng `upsert_custom_field_group` / `upsert_custom_field` không có tham số, bảng không có cột, `_hasChanges` không tính ⇒ gõ vào lưu xong là mất (`upsert_custom_field_group_page.dart` `_descriptionController`, `upsert_custom_field_page.dart` tương tự). Bỏ controller + ô ở cả 2 khổ, không đổi RPC. Prototype đã bỏ 2026-12-08 (`settings.js` `upsertGroupParts` / `upsertFieldParts` / `upsertFieldPage`, `settings-web.js` `upsertGroupWebBody`, ghi chú `cases.js`, test `t2.test.mjs`), chụp lại `upsert-*` 20 ca + `upsert-field__select-900` | Như KI-15 (ô Ghi chú SP-11 / SP-19 đã bỏ) |

### Người dùng chốt 2026-12-08

| # | Câu hỏi | Chốt |
|---|---|---|
| H1 | Ô "Mô tả (tuỳ chọn)" không được lưu: bỏ ô hay lưu thật | **A — bỏ ô** (Q32) |
| H2 | Web: dòng tạm tắt có kéo được không | **Chỉ dòng đang dùng** kéo được; dòng tạm tắt vẫn vẽ ⠿, không thả dòng đang dùng xuống dưới dòng tạm tắt (Q9) |
| H3 | iPhone "Xem trước" ở tạo nhóm | **Đổi theo chữ gõ**: viền đứt khi chưa có tên, liền khi có; tên + icon cập nhật ngay (Q15) |
| H4 | Công tắc cả khu | **`VSwitch`** của DS (Q17) |

## Ảnh

Nguồn: `tools/proto-final/` chụp lại 2026-12-08 sau Q30 (`node tools/capture.mjs settings|cf-|upsert-|store-rule`, 0 lỗi); 900 chụp bằng `--window-size=900,800` + `&w=900`. Cột Flutter: golden Task 7.

| Ca | Proto 390 | Flutter 390 | Proto 1280 | Flutter 1280 |
|---|---|---|---|---|
| cf-group__empty | ![](img/T2-F6/proto-cf-group__empty-390.png) | ![](img/T2-F6/flutter-cf-group__empty-390.png) | ![](img/T2-F6/proto-cf-group__empty-1280.png) | ![](img/T2-F6/flutter-cf-group__empty-1280.png) |
| cf-group__inactive | ![](img/T2-F6/proto-cf-group__inactive-390.png) | ![](img/T2-F6/flutter-cf-group__inactive-390.png) | ![](img/T2-F6/proto-cf-group__inactive-1280.png) | ![](img/T2-F6/flutter-cf-group__inactive-1280.png) |
| cf-group__loaded | ![](img/T2-F6/proto-cf-group__loaded-390.png) | ![](img/T2-F6/flutter-cf-group__loaded-390.png) | ![](img/T2-F6/proto-cf-group__loaded-1280.png) | ![](img/T2-F6/flutter-cf-group__loaded-1280.png) |
| cf-groups__empty | ![](img/T2-F6/proto-cf-groups__empty-390.png) | ![](img/T2-F6/flutter-cf-groups__empty-390.png) | ![](img/T2-F6/proto-cf-groups__empty-1280.png) | ![](img/T2-F6/flutter-cf-groups__empty-1280.png) |
| cf-groups__loaded | ![](img/T2-F6/proto-cf-groups__loaded-390.png) | ![](img/T2-F6/flutter-cf-groups__loaded-390.png) | ![](img/T2-F6/proto-cf-groups__loaded-1280.png) | ![](img/T2-F6/flutter-cf-groups__loaded-1280.png) |
| cf-groups__loading | ![](img/T2-F6/proto-cf-groups__loading-390.png) | ![](img/T2-F6/flutter-cf-groups__loading-390.png) | ![](img/T2-F6/proto-cf-groups__loading-1280.png) | ![](img/T2-F6/flutter-cf-groups__loading-1280.png) |
| settings__default | ![](img/T2-F6/proto-settings__default-390.png) | ![](img/T2-F6/flutter-settings__default-390.png) | ![](img/T2-F6/proto-settings__default-1280.png) | ![](img/T2-F6/flutter-settings__default-1280.png) |
| store-rule-edit__confirm | ![](img/T2-F6/proto-store-rule-edit__confirm-390.png) | ![](img/T2-F6/flutter-store-rule-edit__confirm-390.png) | ![](img/T2-F6/proto-store-rule-edit__confirm-1280.png) | ![](img/T2-F6/flutter-store-rule-edit__confirm-1280.png) |
| store-rule-edit__default | ![](img/T2-F6/proto-store-rule-edit__default-390.png) | ![](img/T2-F6/flutter-store-rule-edit__default-390.png) | ![](img/T2-F6/proto-store-rule-edit__default-1280.png) | ![](img/T2-F6/flutter-store-rule-edit__default-1280.png) |
| store-rule-edit__error | ![](img/T2-F6/proto-store-rule-edit__error-390.png) | ![](img/T2-F6/flutter-store-rule-edit__error-390.png) | ![](img/T2-F6/proto-store-rule-edit__error-1280.png) | ![](img/T2-F6/flutter-store-rule-edit__error-1280.png) |
| store-rule-history__empty | ![](img/T2-F6/proto-store-rule-history__empty-390.png) | ![](img/T2-F6/flutter-store-rule-history__empty-390.png) | ![](img/T2-F6/proto-store-rule-history__empty-1280.png) | ![](img/T2-F6/flutter-store-rule-history__empty-1280.png) |
| store-rule-history__error | ![](img/T2-F6/proto-store-rule-history__error-390.png) | ![](img/T2-F6/flutter-store-rule-history__error-390.png) | ![](img/T2-F6/proto-store-rule-history__error-1280.png) | ![](img/T2-F6/flutter-store-rule-history__error-1280.png) |
| store-rule-history__loaded | ![](img/T2-F6/proto-store-rule-history__loaded-390.png) | ![](img/T2-F6/flutter-store-rule-history__loaded-390.png) | ![](img/T2-F6/proto-store-rule-history__loaded-1280.png) | ![](img/T2-F6/flutter-store-rule-history__loaded-1280.png) |
| store-rule-history__loading | ![](img/T2-F6/proto-store-rule-history__loading-390.png) | ![](img/T2-F6/flutter-store-rule-history__loading-390.png) | ![](img/T2-F6/proto-store-rule-history__loading-1280.png) | ![](img/T2-F6/flutter-store-rule-history__loading-1280.png) |
| store-rule__default | ![](img/T2-F6/proto-store-rule__default-390.png) | ![](img/T2-F6/flutter-store-rule__default-390.png) | ![](img/T2-F6/proto-store-rule__default-1280.png) | ![](img/T2-F6/flutter-store-rule__default-1280.png) |
| store-rule__empty | ![](img/T2-F6/proto-store-rule__empty-390.png) | ![](img/T2-F6/flutter-store-rule__empty-390.png) | ![](img/T2-F6/proto-store-rule__empty-1280.png) | ![](img/T2-F6/flutter-store-rule__empty-1280.png) |
| store-rule__error | ![](img/T2-F6/proto-store-rule__error-390.png) | ![](img/T2-F6/flutter-store-rule__error-390.png) | ![](img/T2-F6/proto-store-rule__error-1280.png) | ![](img/T2-F6/flutter-store-rule__error-1280.png) |
| store-rule__loading | ![](img/T2-F6/proto-store-rule__loading-390.png) | ![](img/T2-F6/flutter-store-rule__loading-390.png) | ![](img/T2-F6/proto-store-rule__loading-1280.png) | ![](img/T2-F6/flutter-store-rule__loading-1280.png) |
| upsert-field__create | ![](img/T2-F6/proto-upsert-field__create-390.png) | ![](img/T2-F6/flutter-upsert-field__create-390.png) | ![](img/T2-F6/proto-upsert-field__create-1280.png) | ![](img/T2-F6/flutter-upsert-field__create-1280.png) |
| upsert-field__deactivate | ![](img/T2-F6/proto-upsert-field__deactivate-390.png) | ![](img/T2-F6/flutter-upsert-field__deactivate-390.png) | ![](img/T2-F6/proto-upsert-field__deactivate-1280.png) | ![](img/T2-F6/flutter-upsert-field__deactivate-1280.png) |
| upsert-field__edit | ![](img/T2-F6/proto-upsert-field__edit-390.png) | ![](img/T2-F6/flutter-upsert-field__edit-390.png) | ![](img/T2-F6/proto-upsert-field__edit-1280.png) | ![](img/T2-F6/flutter-upsert-field__edit-1280.png) |
| upsert-field__locked | ![](img/T2-F6/proto-upsert-field__locked-390.png) | ![](img/T2-F6/flutter-upsert-field__locked-390.png) | ![](img/T2-F6/proto-upsert-field__locked-1280.png) | ![](img/T2-F6/flutter-upsert-field__locked-1280.png) |
| upsert-field__required-confirm | ![](img/T2-F6/proto-upsert-field__required-confirm-390.png) | ![](img/T2-F6/flutter-upsert-field__required-confirm-390.png) | ![](img/T2-F6/proto-upsert-field__required-confirm-1280.png) | ![](img/T2-F6/flutter-upsert-field__required-confirm-1280.png) |
| upsert-field__select | ![](img/T2-F6/proto-upsert-field__select-390.png) | ![](img/T2-F6/flutter-upsert-field__select-390.png) | ![](img/T2-F6/proto-upsert-field__select-1280.png) | ![](img/T2-F6/flutter-upsert-field__select-1280.png) |
| upsert-group__create | ![](img/T2-F6/proto-upsert-group__create-390.png) | ![](img/T2-F6/flutter-upsert-group__create-390.png) | ![](img/T2-F6/proto-upsert-group__create-1280.png) | ![](img/T2-F6/flutter-upsert-group__create-1280.png) |
| upsert-group__deactivate | ![](img/T2-F6/proto-upsert-group__deactivate-390.png) | ![](img/T2-F6/flutter-upsert-group__deactivate-390.png) | ![](img/T2-F6/proto-upsert-group__deactivate-1280.png) | ![](img/T2-F6/flutter-upsert-group__deactivate-1280.png) |
| upsert-group__edit | ![](img/T2-F6/proto-upsert-group__edit-390.png) | ![](img/T2-F6/flutter-upsert-group__edit-390.png) | ![](img/T2-F6/proto-upsert-group__edit-1280.png) | ![](img/T2-F6/flutter-upsert-group__edit-1280.png) |
| upsert-group__leave | ![](img/T2-F6/proto-upsert-group__leave-390.png) | ![](img/T2-F6/flutter-upsert-group__leave-390.png) | ![](img/T2-F6/proto-upsert-group__leave-1280.png) | ![](img/T2-F6/flutter-upsert-group__leave-1280.png) |

Bề ngang khác (900 — không thanh bên, có ←):

| Ca | Prototype | Flutter |
|---|---|---|
| cf-group__loaded | ![](img/T2-F6/proto-cf-group__loaded-900.png) | ![](img/T2-F6/flutter-cf-group__loaded-900.png) |
| cf-groups__loaded | ![](img/T2-F6/proto-cf-groups__loaded-900.png) | ![](img/T2-F6/flutter-cf-groups__loaded-900.png) |
| settings__default | ![](img/T2-F6/proto-settings__default-900.png) | ![](img/T2-F6/flutter-settings__default-900.png) |
| store-rule-edit__default | ![](img/T2-F6/proto-store-rule-edit__default-900.png) | ![](img/T2-F6/flutter-store-rule-edit__default-900.png) |
| store-rule-history__loaded | ![](img/T2-F6/proto-store-rule-history__loaded-900.png) | ![](img/T2-F6/flutter-store-rule-history__loaded-900.png) |
| upsert-field__select | ![](img/T2-F6/proto-upsert-field__select-900.png) | ![](img/T2-F6/flutter-upsert-field__select-900.png) |

Lệch có chủ đích (ghi khi so ảnh): tiền phân cách nghìn **dấu phẩy** ("80,000 đ", "100,000 đ", giá trị đầu ô `VMoneyField` xem trước) theo `formatCatalogCurrency` (F4 Q14, người dùng chốt C) — prototype vẽ dấu chấm (review R2); ô % sửa khung giá hiện "28,0" (R5 = a) — prototype "28.0"; số tiền iPhone SP-18 / SP-19 dùng font Mosaic số đều thay JetBrains Mono; "Tên nhóm *" dùng `VFieldLabel(isRequired)` (dấu * đỏ) thay chữ "*" đen trong nhãn (README 100); công tắc `VSwitch` (H4); hộp "Bật bắt buộc" là `showVConfirmDialog` của DS (bo, đệm theo DS); web ca `upsert-field__*`: chân hộp thoại không cuộn theo thân (prototype cắt thân ở 800 cao).

## Code prototype (chép nguyên văn)

#### Web (chốt 2026-12-01, sửa Q30, Q32) — `app/settings-web.js:1-126`

```js
// SP-14 Cài đặt sản phẩm trên web (khung ≥ 1024) — bố cục chốt qua Impeccable Live 2026-12-01.
// Trong khung (thanh bên, "Quản lý" sáng): cột trái 300 = tiêu đề "Sản phẩm" + 2 mục (mục đang chọn nền xanh nhạt);
// cột phải mở luôn nội dung mục: SP-18 "Giá sàn & Giá niêm yết" (mặc định) hoặc SP-15 "Nhóm & trường thông tin" (không nút ‹).
// Màn sâu hơn (sửa quy tắc, lịch sử, chi tiết / tạo nhóm, trường) giữ trang riêng như cũ. iPhone giữ settingsPage.
import { icon } from '../shared/icons.js';
import { esc } from './ds.js';

export const SETTINGS_ITEMS = [
  ['tag', 'Giá sàn & Giá niêm yết', 'Cấu hình khung giá cửa hàng dùng làm mặc định khi định giá sản phẩm'],
  ['list', 'Nhóm & trường thông tin', 'Cấu hình các nhóm và trường thông tin bổ sung cho sản phẩm'],
];

/** active: 0 = khung giá cửa hàng, 1 = nhóm & trường; right: HTML trang của mục (storeRulePage / groupsPage).
 *  back (T2-F6, 2026-12-08): cửa sổ 840–1023 không có thanh bên, route ngoài nhánh tab nên không có thanh dưới → nút ← trước "Sản phẩm" về Thiết lập (/more/settings). */
export function settingsWebPage(active, right, back = false) {
  const nav = SETTINGS_ITEMS.map(([ic, t, d], i) => `<button type="button" class="t2st-nav__i${i === active ? ' is-on' : ''}"${i === active ? ' aria-current="page"' : ''}><span class="t2st-nav__ic">${icon(ic)}</span><span><b>${esc(t)}</b><small>${esc(d)}</small></span></button>`).join('');
  const h1 = back ? `<div class="t2st-navhead"><button type="button" class="t2st-back" aria-label="Quay lại">${icon('arrowLeft')}</button><h1>Sản phẩm</h1></div>` : '<h1>Sản phẩm</h1>';
  return `<div class="t2-page t2st2"><nav class="t2st-nav" aria-label="Cài đặt sản phẩm">${h1}${nav}</nav><section class="t2st2-main">${right}</section></div>`;
}

// SP-15 nhóm & trường thông tin trên web (chốt Impeccable Live 2026-12-01): cột phải của trang thiết lập.
// Tiêu đề + nút viền "+ Thêm nhóm"; câu hướng dẫn kéo thả thành dòng chữ xám (không banner vàng);
// bảng: tay kéo · Nhóm (emoji + tên) · Trường ("n trường • m bắt buộc") · Trạng thái (badge) · ›.
import { GROUPS } from './settings.js';
import { badge } from './ds.js';

export function groupsWebBody(kind) {
  const head = `<header class="t2gr-head"><h2>Nhóm &amp; trường thông tin</h2>${kind === 'loaded' ? `<button type="button" class="t2-btn t2-btn--secondary t2gr-add">${icon('plus')}<span>Thêm nhóm</span></button>` : ''}</header>`;
  if (kind === 'loading') return `<div class="t2gr">${head}<div class="t2gr-state"><span class="t2-spin t2-spin--material"></span></div></div>`;
  if (kind === 'empty') return `<div class="t2gr">${head}<div class="t2gr-state t2gr-state--empty">${icon('inbox')}<p>Chưa có nhóm thông tin nào</p><button type="button" class="t2-btn t2-btn--primary"><span>Tạo mẫu mặc định</span></button></div></div>`;
  const grip = `<span class="t2gr-grip" aria-hidden="true">${icon('grip')}</span>`;
  const rows = GROUPS.map((g) => `<div class="t2gr-tr${g.active ? '' : ' is-off'}" role="row">${grip}<span class="t2gr-name"><i>${g.emoji}</i><b>${esc(g.name)}</b></span><span class="t2gr-meta">${g.fields} trường • ${g.required} bắt buộc</span><span>${badge(g.active ? 'Đang dùng' : 'Tạm tắt', { tone: g.active ? 'success' : 'neutral', small: true })}</span><span class="t2gr-chev">${icon('chevronRight')}</span></div>`).join('');
  return `<div class="t2gr">${head}<p class="t2gr-hint">${icon('info')}<span>Thứ tự nhóm và trường sẽ hiển thị tương ứng trong màn hình sản phẩm. Kéo <i class="t2gr-gripi">${icon('grip')}</i> để sắp xếp.</span></p><div class="t2gr-table" role="table"><div class="t2gr-tr t2gr-tr--head" role="row"><span></span><span>Nhóm</span><span>Trường</span><span>Trạng thái</span><span></span></div>${rows}</div></div>`;
}

// SP-16 chi tiết nhóm trên web (chốt Impeccable Live 2026-12-01): cột phải của trang thiết lập (mục 2 sáng).
// Đường dẫn "‹ Nhóm & trường thông tin"; đầu: emoji 48 + tên + pill trạng thái + "n trường • m bắt buộc" + nút viền "Sửa nhóm" | "+ Thêm trường";
// "TRƯỜNG THÔNG TIN" + bảng: tay kéo · Tên trường (*) · Kiểu · Thuộc tính (chip) · [Tạm tắt] · ›. Rỗng: khung như iPhone.
// T2-F6 (2026-12-08): cột Kiểu dùng tên tiếng Việt như iPhone (FIELD_TYPE_VI), bỏ "Text" / "Single select".
import { FIELDS, FIELD_TYPE_VI } from './settings.js';

export function groupDetailWebBody(kind) {
  const active = kind !== 'inactive';
  const empty = kind === 'empty';
  const btn = (ic, l) => `<button type="button" class="t2-btn t2-btn--secondary t2gd-btn">${icon(ic)}<span>${l}</span></button>`;
  const head = `<nav class="t2gd-crumb"><button type="button" class="t2gd-back">${icon('chevronLeft')}<span>Nhóm &amp; trường thông tin</span></button></nav>
    <header class="t2gd-head"><span class="t2gd-emo">💊</span><div><h2>Thông tin dược</h2><p><span class="t2-pill${active ? ' is-on' : ''}">${active ? 'Đang dùng' : 'Tạm tắt'}</span><span>${empty ? 0 : 4} trường • ${empty ? 0 : 1} bắt buộc</span></p></div><span class="t2gd-acts">${btn('edit', 'Sửa nhóm')}${btn('plus', 'Thêm trường')}</span></header>`;
  if (empty) return `<div class="t2gr">${head}<div class="t2gd-empty"><span class="t2gd-empty__ic">${icon('listCheck')}</span><b>Chưa có trường nào</b><p>Thêm trường đầu tiên cho nhóm này.</p></div></div>`;
  const grip = `<span class="t2gr-grip" aria-hidden="true">${icon('grip')}</span>`;
  const flags = (f) => [f.required && 'Bắt buộc', f.search && 'Tìm kiếm', f.filter && 'Lọc', f.list && 'Hiển thị'].filter(Boolean);
  const rows = FIELDS.map((f) => `<div class="t2gr-tr t2gd-tr${f.active ? '' : ' is-off'}" role="row">${grip}<span class="t2gr-name"><b>${esc(f.name)}</b>${f.required ? '<i class="t2-req">*</i>' : ''}</span><span class="t2gr-meta">${FIELD_TYPE_VI[f.type]}</span><span class="t2gd-flags">${flags(f).map((x) => `<em>${x}</em>`).join('') || '<i class="t2gd-none">—</i>'}</span><span>${f.active ? '' : badge('Tạm tắt', { tone: 'neutral', small: true })}</span><span class="t2gr-chev">${icon('chevronRight')}</span></div>`).join('');
  return `<div class="t2gr">${head}<p class="t2-caps t2gd-caps">TRƯỜNG THÔNG TIN</p><div class="t2gr-table" role="table"><div class="t2gr-tr t2gd-tr t2gr-tr--head" role="row"><span></span><span>Tên trường</span><span>Kiểu</span><span>Thuộc tính</span><span></span><span></span></div>${rows}</div></div>`;
}

// SP-16 tạo / sửa nhóm trên web (chốt Impeccable Live 2026-12-01): thân của formDialog 600 (pcc-web.js) mở trên trang thiết lập.
// Ô icon 56×44 đứng cạnh ô "Tên nhóm *" trên một hàng; câu gợi ý icon; lưới emoji 10 cột thu trong khung cao 2 hàng có cuộn;
// sửa → (T2-F6 2026-12-08: bỏ "Mô tả (tuỳ chọn)", RPC không lưu)  thêm "Trạng thái hoạt động". Chữ và ô như upsertGroupParts (settings.js).
export function upsertGroupWebBody(P) {
  return `<div class="t2ug-row"><div class="t2ug-ic"><span class="t2-label">Icon</span><button type="button" class="t2ug-big" aria-label="Chọn icon">${P.sel}</button></div><div class="t2ug-name">${P.name}</div></div><p class="t2-small t2ug-hint">Icon sẽ hiển thị trên card nhóm ở màn hình chi tiết sản phẩm và tạo sản phẩm.</p><div class="t2ug-grid">${P.grid}</div>${P.status ? `<div class="t2ug-status">${P.status}</div>` : ''}`;
}

// SP-17 "THUỘC TÍNH" trên web (chốt Impeccable Live 2026-12-01): nhóm chip bật / tắt thay các hàng công tắc.
// Chip tắt: viền xám + dấu +; bật: nền xanh nhạt + dấu ✓. Câu phụ của thuộc tính đang bật hiện dưới nhóm chip.
export function propChips(items) {
  const chips = items.map(([l, on]) => `<button type="button" class="t2pp-chip${on ? ' is-on' : ''}" aria-pressed="${on}">${icon(on ? 'check' : 'plus')}<span>${esc(l)}</span></button>`).join('');
  const notes = items.filter(([, on, sub]) => on && sub).map(([, , sub]) => `<li>${esc(sub)}</li>`).join('');
  return `<p class="t2-caps">THUỘC TÍNH</p><div class="t2pp" role="group" aria-label="Thuộc tính">${chips}</div>${notes ? `<ul class="t2pp-notes">${notes}</ul>` : ''}`;
}

// SP-18 khung giá cửa hàng trên web (chốt Impeccable Live 2026-12-01): cột phải của trang thiết lập (mục 1 sáng).
// Tiêu đề + câu giới thiệu + nút viền "✎ Sửa"; "CẤU HÌNH HIỆN TẠI" = 2 ô số lớn cạnh nhau (không tô đỏ giá sàn);
// dải ví dụ Giá cơ sở 80.000 đ → Giá niêm yết · Giá sàn (tính từ tỷ lệ); "Lưu ý" thành danh sách chữ xám; "Lịch sử thay đổi ›".
import { RULE, ruleValues } from './settings.js';
import { money } from './data.js';

export function storeRuleWebBody(kind) {
  const head = `<header class="t2sr-head"><div><h2>Giá sàn &amp; Giá niêm yết</h2><p>Các đơn vị chọn <strong>"Theo khung giá cửa hàng"</strong> sẽ tự động áp dụng tỷ lệ dưới đây để tính Giá niêm yết và Giá sàn từ Giá cơ sở.</p></div>${kind === 'loading' ? '' : `<button type="button" class="t2-btn t2-btn--secondary t2sr-edit">${icon('edit')}<span>Sửa</span></button>`}</header>`;
  if (kind === 'loading') return `<div class="t2sr">${head}<div class="t2gr-state"><span class="t2-spin t2-spin--material"></span></div></div>`;
  const rule = kind === 'empty' ? null : RULE;
  const [lv, fv] = ruleValues(rule);
  const err = kind === 'error' ? `<div class="t2-errbanner t2sr-err">${icon('error')}<span>Đã xảy ra lỗi. Vui lòng thử lại.</span><button type="button" class="t2-ctabtn t2-ctabtn--plain">Thử lại</button></div>` : '';
  const tile = (ic, l, sub, val) => `<div class="t2sr-tile"><span class="t2sr-ic">${icon(ic)}</span><span class="t2sr-tile__l"><b>${l}</b><small>${sub}</small></span><strong>${val}</strong></div>`;
  const base = 80000;
  const ex = rule ? `<div class="t2sr-ex"><span><small>Giá cơ sở</small><b>${money(base)}</b></span>${icon('arrowRight')}<span><small>Giá niêm yết</small><b>${money(base * (1 + rule.list))}</b></span><span><small>Giá sàn</small><b>${money(base * (1 + rule.floor))}</b></span></div>` : '';
  const empty = rule ? '' : '<p class="t2-small t2sr-emptynote">Chưa cấu hình khung giá cửa hàng. Nhấn Sửa để thiết lập tỷ lệ lãi và giá sàn.</p>';
  return `<div class="t2sr">${err}${head}<p class="t2-caps t2sr-caps">CẤU HÌNH HIỆN TẠI</p>${empty}<div class="t2sr-tiles">${tile('trendingUp', 'Giá niêm yết', 'Tỷ lệ lãi so với Giá cơ sở', lv)}${tile('trendingDown', 'Giá sàn', 'Tỷ lệ sàn so với Giá cơ sở', fv)}</div>${ex}
    <div class="t2sr-notes"><b>${icon('info')}Lưu ý</b><ul><li>Giá sẽ tự cập nhật cho các đơn vị chọn <strong>"Theo khung giá cửa hàng"</strong>.</li><li>Không áp dụng cho đơn vị chọn <strong>"Tự động riêng theo cấu hình"</strong> hoặc <strong>"Nhập thủ công"</strong>.</li></ul></div>
    <button type="button" class="t2sr-hist">${icon('history')}<span><b>Lịch sử thay đổi</b><small>Xem các thay đổi khung giá cửa hàng</small></span>${icon('chevronRight')}</button></div>`;
}

// SP-19 chỉnh sửa khung giá cửa hàng trên web (chốt Impeccable Live 2026-12-01): thân của formDialog 600 mở trên SP-18.
// Câu thông tin chữ xám; 2 ô % một dòng cạnh nhau (▲ ▼ trong ô, câu "Tính theo % trên Giá cơ sở" một lần);
// "XEM TRƯỚC VỚI VÍ DỤ": ô giá cơ sở ví dụ + giá dự kiến (chữ đen). Lỗi "Giá sàn không được lớn hơn giá niêm yết." dưới ô sàn.
export function storeRuleEditWebBody(kind) {
  const err = kind === 'error';
  const list = 28;
  const floor = err ? 35 : 14;
  const pct = (label, val, e) => `<div class="t2re-f"><span class="t2-label">${label}</span><div class="t2re-in${e ? ' is-invalid' : ''}"><input value="${val.toFixed(1)}" inputmode="decimal" aria-invalid="${!!e}"><span class="t2re-suf">%</span><span class="t2re-step"><button type="button" aria-label="Tăng 0,1">${icon('chevronUp')}</button><button type="button" aria-label="Giảm 0,1">${icon('chevronDown')}</button></span></div>${e ? `<small class="is-err">${e}</small>` : '<small>Tính theo % trên Giá cơ sở</small>'}</div>`;
  const base = 100000;
  return `<p class="t2re-info">${icon('info')}<span>Tỷ lệ dưới đây sẽ được áp dụng cho mọi đơn vị chọn <strong>"Theo khung giá cửa hàng"</strong>.</span></p>
    <div class="t2re-pair">${pct('Giá niêm yết (tỷ lệ lãi)', list)}${pct('Giá sàn (tỷ lệ sàn)', floor, err ? 'Giá sàn không được lớn hơn giá niêm yết.' : '')}</div>
    <div class="t2re-prev"><span class="t2-caps">XEM TRƯỚC VỚI VÍ DỤ</span><div class="t2re-base"><span class="t2-label">Giá cơ sở (ví dụ)</span><div class="t2re-in t2re-in--money"><input value="100.000"><span class="t2re-suf">đ</span></div></div>
    <dl><dt>Giá niêm yết (dự kiến)</dt><dd>${money(base * (1 + list / 100))}</dd><dt>Giá sàn (dự kiến)</dt><dd>${money(base * (1 + floor / 100))}</dd></dl></div>`;
}

// SP-20 lịch sử khung giá cửa hàng trên web (chốt Impeccable Live 2026-12-01): hộp thoại bảng 760 trên SP-18 (cùng khuôn SP-22).
// Câu thông tin chữ xám; bảng Thời gian (+ "Hiện tại") · Giá niêm yết · Giá sàn (tỷ lệ đậm + "trước → sau") · Người làm.
import { RULE_HIST, pct1 } from './settings.js';

export function ruleHistoryDialog(kind) {
  let body;
  if (kind === 'loading') body = '<div class="t2fd-loading"><span class="t2-spin t2-spin--material"></span></div>';
  else if (kind === 'error') body = '<p class="t2pb-err">Đã xảy ra lỗi. Vui lòng thử lại.</p>';
  else {
    const info = `<p class="t2re-info">${icon('info')}<span>Lịch sử chỉ ghi nhận các thay đổi khung giá cửa hàng.</span></p>`;
    if (kind === 'empty') body = `${info}<div class="t2hs-state is-empty">${icon('history')}<p>Chưa có lịch sử thay đổi</p></div>`;
    else {
      const val = (pair, plus) => `<b>${plus ? '+' : ''}${pct1(pair[1])}%</b>${pair[0] != null ? `<small>${plus ? '+' : ''}${pct1(pair[0])}% → ${plus ? '+' : ''}${pct1(pair[1])}%</small>` : ''}`;
      const rows = RULE_HIST.map((e) => `<div class="t2rh-tr" role="row"><span class="t2rh-at"><time>${esc(e.at)}</time>${e.current ? '<em class="t2rh-cur">Hiện tại</em>' : ''}</span><span class="is-num t2rh-v">${val(e.list, true)}</span><span class="is-num t2rh-v">${val(e.floor)}</span><span class="t2rh-who">${esc(e.actor)}</span></div>`).join('');
      body = `${info}<div class="t2rh-table" role="table"><div class="t2rh-tr t2rh-tr--head" role="row"><span>Thời gian</span><span class="is-num">Giá niêm yết</span><span class="is-num">Giá sàn</span><span>Người làm</span></div>${rows}</div>`;
    }
  }
  return `<div class="sh-scrim sh-scrim--dialog"><section class="t2-dialog t2rh-dlg" role="dialog" aria-modal="true" aria-label="Lịch sử thay đổi">
    <div class="t2cl-head"><div><h2>Lịch sử thay đổi</h2></div><button type="button" class="t2lc-close" aria-label="Đóng">${icon('close')}</button></div>
    <div class="t2rh-body">${body}</div></section></div>`;
}

```

#### iPhone (chốt 2026-12-03, sửa Q30, Q32) — `app/settings.js:1-323`

```js
// Đợt 4 — Cài đặt sản phẩm (/more/product-settings/…, route gốc ngoài khung: web không có thanh bên, thân cột 720).
// Nguồn Flutter (apps/erp/lib/features/catalog/presentation/):
//   pages/settings/product_settings_page.dart (SP-14), custom_field_groups_page.dart (SP-15), custom_field_group_detail_page.dart +
//   upsert_custom_field_group_page.dart (SP-16), upsert_custom_field_page.dart (SP-17), store_price_rule_settings_page.dart (SP-18),
//   edit_store_price_rule_page.dart (SP-19), store_price_rule_change_history_page.dart (SP-20);
//   widgets/{custom_field_group_deactivate_confirm_sheet, custom_field_deactivate_confirm_sheet, unsaved_changes_confirm_sheet,
//   store_price_rule_save_confirm_sheet, store_price_rule_change_history_entry_card, product_form_bottom_bar}.dart;
//   packages/c45_design_system/lib/src/components/v_modal.dart (showVConfirmDialog).
import { icon } from '../shared/icons.js';
import { appBar, badge, button, card, esc, field, gap, iconBox, input, scaffold, select, suffixText } from './ds.js';
import { money } from './data.js';
import { formBar } from './sub.js';

const back = () => `<button type="button" class="t2-appbar__back" aria-label="Quay lại">${icon('arrowLeft')}</button>`;
const page = (v, { title, body, bottomBar = '', arrow = false, actions = '' }) => scaffold({
  appbar: appBar(title, { leading: arrow ? back() : '', back: !arrow, actions }), body, bottomBar, placeWidth: v.width, windowWidth: v.width,
});
const center = (html) => `<div class="t2-center">${html}</div>`;
const spinner = () => center('<span class="t2-spin t2-spin--material"></span>');

// ---------------------------------------------------------------- hàm thuần (đối chiếu Dart)

/** Store rule: tỉ lệ × 100 toStringAsFixed(1); giá niêm yết có "+", giá sàn không. */
export const pct1 = (r) => (r * 100).toFixed(1);
export const ruleValues = (rule) => (rule ? [`+${pct1(rule.list)}%`, `${pct1(rule.floor)}%`] : ['—', '—']);
/** _formatDelta: "(+25.0% → +28.0%)"; không có giá trị trước → null. */
export const deltaText = (before, after, prefix = '') => (before == null ? null : `(${prefix}${pct1(before)}% → ${prefix}${pct1(after)}%)`);
/** Nhãn kiểu trường ở thẻ trường (_buildFieldCard) — khác nhãn ở ô chọn kiểu dữ liệu (labelVi). */
export const TYPE_CARD = { text: 'Text', number: 'Số', date: 'Ngày tháng', boolean: 'Bật/Tắt', singleSelect: 'Single select' };
// T2-F6 (2026-12-08): một bộ tên kiểu cho mọi chỗ (ô chọn web, bảng web, iPhone) — như FIELD_TYPE_VI.
export const TYPE_SELECT = { text: 'Văn bản', number: 'Số', singleSelect: 'Tuỳ chọn', date: 'Ngày', boolean: 'Có / không' };
/** Dòng phụ thẻ trường: kiểu • Bắt buộc • Tìm kiếm • Lọc • Hiển thị. */
export const fieldMeta = (f) => [TYPE_CARD[f.type], ...(f.required ? ['Bắt buộc'] : []), ...[f.search && 'Tìm kiếm', f.filter && 'Lọc', f.list && 'Hiển thị'].filter(Boolean)].join(' • ');

// ---------------------------------------------------------------- SP-14

/** ProductSettingsPage: VPageScaffold("Sản phẩm", ‹). ListView đệm 16; 2 VCard (đệm 16 / 14): VIconBox 44 (nền surface, icon primary 20, bo 12), khe 12, tiêu đề H4 w700 + mô tả 2 dòng, chevron 20. */
/** SP-14 iPhone (chốt Impeccable Live 2026-12-03): tiêu đề "Cài đặt sản phẩm" (khỏi trùng danh sách "Sản phẩm"); một khối 2 dòng — icon 36 nền xanh nhạt · tên + mô tả ngắn · ›. */
export function settingsPage(v) {
  const row = (ic, t, d) => `<li><span class="t2sx-ic">${icon(ic)}</span><span class="t2sx-t"><b>${esc(t)}</b><small>${esc(d)}</small></span><i class="t2sx-chev">${icon('chevronRight')}</i></li>`;
  const body = `<div class="t2-subscroll"><ul class="t2sx-list">${row('tag', 'Giá sàn & Giá niêm yết', 'Khung giá mặc định khi định giá sản phẩm')}${row('list', 'Nhóm & trường thông tin', 'Thông tin bổ sung cho sản phẩm')}</ul></div>`;
  return page(v, { title: 'Cài đặt sản phẩm', body });
}

// ---------------------------------------------------------------- SP-15 nhóm

export const GROUPS = [
  { name: 'Thông tin dược', emoji: '💊', fields: 4, required: 1, active: true },
  { name: 'Dinh dưỡng', emoji: '🥛', fields: 3, required: 0, active: true },
  { name: 'Quy cách cũ', emoji: '📦', fields: 2, required: 1, active: false },
];
const grip = () => `<span class="t2-grip">${icon('grip')}</span>`;

/**
 * CustomFieldGroupsPage: VPageScaffold("Nhóm & trường thông tin", ‹, action IconButton + primary). Banner vàng tự vẽ (bo 8, đệm 12) "Thứ tự … Kéo ⠿ để sắp xếp.";
 * thẻ nhóm VCard(16): tay kéo textMuted + khe 12, tên H4 w600, VBadge "Đang dùng" / "Tạm tắt" (cỡ thường), "n trường • m bắt buộc", chevron textMuted. Nhóm tắt xuống cuối.
 * Rỗng: icon inbox 64 textMuted + "Chưa có nhóm thông tin nào" + "Tạo mẫu mặc định". Lỗi: chỉ toast.
 */
export function groupsPage(kind, v) {
  const add = `<button type="button" class="t2-icon-btn t2-icon-btn--brand" aria-label="Thêm nhóm">${icon('plus')}</button>`;
  let body;
  if (kind === 'loading') body = spinner();
  else if (kind === 'empty') body = center(`<div class="t2-histstate is-muted64">${icon('inbox')}${gap(16)}<p>Chưa có nhóm thông tin nào</p>${gap(16)}${button('Tạo mẫu mặc định')}</div>`);
  else {
    // iPhone (chốt Impeccable Live 2026-12-03): hai phần "Đang dùng (n)" / "Tạm tắt (n)", mỗi phần một khối dòng — tay kéo ⠿ (chỉ nhóm đang dùng)
    // · tên + "n trường · m bắt buộc" · ›; banner vàng thành câu nhỏ dưới khối đang dùng; nhóm tắt nền xám, chữ mờ.
    const row = (g) => `<li class="${g.active ? '' : 'is-off'}">${g.active ? `<i class="t2gx-grip">${icon('grip')}</i>` : ''}<span class="t2gx-t"><b>${esc(g.name)}</b><small>${g.fields} trường · ${g.required} bắt buộc</small></span><i class="t2gx-chev">${icon('chevronRight')}</i></li>`;
    const on = GROUPS.filter((g) => g.active);
    const off = GROUPS.filter((g) => !g.active);
    body = `<div class="t2-setlist t2gx"><p class="t2gx-h">Đang dùng (${on.length})</p><ul class="t2gx-list">${on.map(row).join('')}</ul><p class="t2gx-hint">Thứ tự ở đây là thứ tự hiện trong hồ sơ sản phẩm. Giữ ${icon('grip')} và kéo để sắp xếp.</p>${off.length ? `<p class="t2gx-h">Tạm tắt (${off.length})</p><ul class="t2gx-list">${off.map(row).join('')}</ul>` : ''}</div>`;
  }
  return page(v, { title: 'Nhóm & trường thông tin', body, actions: add });
}

// ---------------------------------------------------------------- SP-16 chi tiết nhóm

export const FIELDS = [
  { name: 'Dạng bào chế', type: 'singleSelect', required: true, search: true, filter: true, list: true, active: true },
  { name: 'Hàm lượng (mg)', type: 'number', list: true, active: true }, // T2-F6: số không có "Tìm kiếm" (BR-48)
  { name: 'Kê đơn', type: 'boolean', filter: true, active: true },
  { name: 'Ghi chú cũ', type: 'text', active: false },
];

/**
 * CustomFieldGroupDetailPage: VPageScaffold(tên nhóm, ‹, action ⋮ → mở sửa nhóm). Hàng: nhãn tự vẽ "Đang dùng" (pill, đệm 8 / 2) + "n trường • m bắt buộc";
 * hàng "TRƯỜNG THÔNG TIN" | "+ Thêm trường" (chữ success 13, không vùng chạm 44); thẻ trường: tay kéo, tên H4 w600 + "*" đỏ + [nhãn "Tạm tắt"], dòng phụ, chevron.
 * Rỗng: khung trắng bo 12 đệm 40 / 16: hộp successBg + icon 32, "Chưa có trường nào" H4, câu, khe 24, "+ Thêm trường thông tin" — hai lối thêm.
 */
/** Dòng phụ trường (iPhone): "Tuỳ chọn · Tìm kiếm · Lọc · Hiện ở danh sách" — chữ Việt, bỏ "Bắt buộc" (đã có * đỏ). */
export const FIELD_TYPE_VI = { singleSelect: 'Tuỳ chọn', number: 'Số', boolean: 'Có / không', text: 'Văn bản', date: 'Ngày' };
const fieldMetaShort = (f) => [FIELD_TYPE_VI[f.type] ?? f.type, f.search && 'Tìm kiếm', f.filter && 'Lọc', f.list && 'Hiện ở danh sách'].filter(Boolean).join(' · ');

export function groupDetailPage(kind, v) {
  const active = kind !== 'inactive';
  const more = `<button type="button" class="t2-icon-btn" aria-label="Sửa nhóm">${icon('moreVert')}</button>`;
  // iPhone (chốt Impeccable Live 2026-12-03): thẻ tóm tắt (emoji 44 · tên · "n trường · m bắt buộc" · nhãn Đang dùng / Tạm tắt);
  // "Trường thông tin (n)" | "+ Thêm trường"; một khối dòng: ⠿ · tên (+ * đỏ) · "Kiểu · thuộc tính" · [Tạm tắt] · ›. Rỗng: bỏ nút thêm ở hàng trên (chỉ một lối thêm).
  const empty = kind === 'empty';
  const status = `<div class="t2fx-sum"><span class="t2fx-emo">💊</span><span class="t2fx-t"><b>Thông tin dược</b><small>${empty ? 0 : 4} trường · ${empty ? 0 : 1} bắt buộc</small></span><span class="t2fx-pill${active ? '' : ' is-off'}">${active ? 'Đang dùng' : 'Tạm tắt'}</span></div>`;
  const head = `<div class="t2fx-bar"><p class="t2fx-h">Trường thông tin (${empty ? 0 : FIELDS.length})</p>${empty ? '' : `<button type="button" class="t2fx-add">${icon('plus')}<span>Thêm trường</span></button>`}</div>`;
  let list;
  if (empty) {
    list = `<div class="t2-fieldempty"><span class="t2-fieldempty__ic">${icon('listCheck')}</span>${gap(16)}<b>Chưa có trường nào</b>${gap(8)}<p>Thêm trường đầu tiên cho nhóm này.</p>${gap(24)}${button('Thêm trường thông tin', { cls: 't2-btn--lead' })}</div>`;
  } else {
    const row = (f) => `<li class="${f.active ? '' : 'is-off'}">${f.active ? `<i class="t2fx-grip">${icon('grip')}</i>` : ''}<span class="t2fx-t"><b>${esc(f.name)}${f.required ? '<i class="t2fx-req"> *</i>' : ''}</b><small>${esc(fieldMetaShort(f))}</small></span>${f.active ? '' : '<span class="t2fx-off">Tạm tắt</span>'}<i class="t2fx-chev">${icon('chevronRight')}</i></li>`;
    list = `<ul class="t2fx-list">${FIELDS.map(row).join('')}</ul><p class="t2fx-hint">Giữ ${icon('grip')} và kéo để đổi thứ tự hiện trong hồ sơ sản phẩm.</p>`;
  }
  const body = `<div class="t2-setscroll t2fx">${status}${head}${list}</div>`;
  return page(v, { title: 'Thông tin dược', body, actions: more });
}

// ---------------------------------------------------------------- SP-16 tạo / sửa nhóm

const EMOJIS = ['💊', '🧪', '💉', '🩺', '🧬', '🧫', '🏥', '🌡️', '📦', '🏷️', '📋', '📝', '🗂️', '🧾', '🔒', '⚠️', '🐄', '🐖', '🐔', '🐟', '🐶', '🐱', '🌾', '🏭', '🥛', '🍖', '🌿', '🔬', '🧴', '🧰'];

/** Switch Material tự cấu hình: bật nền success, **tắt nền borderStrong** (VSwitch dùng borderInput đậm hơn). */
const mswitch = (on) => `<span class="t2-switch-hit"><span class="t2-switch t2-switch--light${on ? ' is-on' : ''}"><i></i></span></span>`;

/**
 * UpsertCustomFieldGroupPage: VPageScaffold("Tạo nhóm thông tin" / "Sửa nhóm thông tin", arrowBack). ListView đệm 16: "Icon" bodyDefault w600;
 * ô 56 (emoji 28) + câu nhỏ; lưới **8 cột** emoji (ô bo 8, chọn → surfaceBrand + viền primary); "Tên nhóm *" (dấu * nằm trong chữ nhãn, cùng màu);
 * [sửa: "Trạng thái hoạt động" + Switch]. bottomBar ProductFormBottomBar.
 */
/** Thân màn tạo / sửa nhóm (dùng chung trang iPhone và bản web): { sel, grid, iconBlock, name, status }.
 *  T2-F6 (2026-12-08): bỏ ô "Mô tả (tuỳ chọn)" — RPC không lưu mô tả (người dùng chốt, TH-02 KI-29). */
export function upsertGroupParts(kind) {
  const edit = kind !== 'create';
  const sel = edit ? '💊' : '📋';
  const grid = `<div class="t2-emojigrid">${EMOJIS.map((e) => `<span class="t2-emoji${e === sel ? ' is-on' : ''}">${e}</span>`).join('')}</div>`;
  const iconBlock = `<b class="t2-bodyb">Icon</b>${gap(8)}<div class="t2-iconpick"><span class="t2-iconpick__big">${sel}</span><p class="t2-small">Icon sẽ hiển thị trên card nhóm ở màn hình chi tiết sản phẩm và tạo sản phẩm.</p></div>`;
  const name = field({ label: 'Tên nhóm *', control: input({ value: edit ? 'Thông tin dược' : '', hint: 'Nhập tên nhóm' }) });
  const status = edit ? `<div class="t2-swrow"><b class="t2-bodyb">Trạng thái hoạt động</b>${mswitch(true)}</div>` : '';
  return { edit, sel, grid, iconBlock, name, status };
}

/**
 * SP-16 tạo / sửa nhóm iPhone (chốt Impeccable Live 2026-12-03): "Xem trước" thẻ nhóm (emoji · tên · số trường; tạo mới chữ mờ),
 * "Icon" lưới emoji 6 cột trong một khối, rồi "Tên nhóm *", [sửa: "Trạng thái hoạt động" + Switch]. Mỗi phần cách 20.
 */
export function upsertGroupPage(kind, v) {
  const { edit, sel, name, status } = upsertGroupParts(kind);
  const sec = (x) => `<section class="t2gq-sec">${x}</section>`;
  const prev = `<div class="t2gq-prev${edit ? ' is-set' : ''}"><span class="t2gq-big">${sel}</span><span><b>${edit ? 'Thông tin dược' : 'Tên nhóm'}</b><small>${edit ? '4 trường · 1 bắt buộc' : '0 trường · 0 bắt buộc'}</small></span></div>`;
  const grid = `<div class="t2gq-grid">${EMOJIS.map((e) => `<span class="${e === sel ? 'is-on' : ''}">${e}</span>`).join('')}</div>`;
  const body = `<div class="t2-subscroll t2gq">${sec(`<p class="t2gq-lab">Xem trước</p>${prev}`)}${sec(`<p class="t2gq-lab">Icon</p>${grid}`)}${sec(name)}${status ? sec(status) : ''}</div>`;
  return page(v, { title: edit ? 'Sửa nhóm thông tin' : 'Tạo nhóm thông tin', body, arrow: true, bottomBar: formBar({ enabled: kind === 'create-dirty' }) });
}

// ---------------------------------------------------------------- SP-17 tạo / sửa trường

/**
 * UpsertCustomFieldPage: VPageScaffold("Tạo trường thông tin" / "Cấu hình trường", arrowBack). Tên, VSelect "Kiểu dữ liệu" (+ câu cảnh báo), "Nhóm" (ô tắt mờ),
 * [Tùy chọn: nhãn bodySmall w600 | TextButton.icon "+ Thêm"; mỗi dòng: tay kéo 16 + ô + IconButton thùng rác đỏ], "THUỘC TÍNH" + khung bo 12 các hàng Switch (đệm 16 / 12, gạch ngăn),
 * [sửa: "TRẠNG THÁI" + khung "Đang dùng"]; khe 40. bottomBar ProductFormBottomBar.
 */
/** Các phần của màn tạo / sửa trường (dùng chung trang iPhone và bản web): { edit, info, opts, props, status }. */
export function upsertFieldParts(kind) {
  const edit = kind === 'edit' || kind === 'locked';
  const type = kind === 'select' || edit ? 'singleSelect' : 'text';
  const req = edit || kind === 'select';
  const warn = kind === 'locked' ? '<p class="t2-small t2-small--warn">Không đổi được kiểu dữ liệu do đã có dữ liệu.</p>' : kind === 'edit' ? '<p class="t2-small t2-small--warn">Thay đổi kiểu dữ liệu có thể ảnh hưởng đến tương thích dữ liệu cũ.</p>' : '';
  const opts = type === 'singleSelect'
    ? `${gap(24)}<div class="t2-optshead"><b>Tùy chọn</b><button type="button" class="t2-textbtn-icon t2-textbtn-icon--fg">${icon('plus')}<span>Thêm</span></button></div>${gap(12)}${['Viên nén', 'Dung dịch', 'Bột'].map((o) => `<div class="t2-optrow"><span class="t2-grip t2-grip--16">${icon('grip')}</span>${input({ value: o, hint: 'Nhập tên tùy chọn' })}<button type="button" class="t2-icon-btn t2-icon-btn--danger" aria-label="Xoá">${icon('trash')}</button></div>`).join('')}`
    : '';
  const prow = (l, on, sub = '') => `<div class="t2-proprow"><span><b>${esc(l)}</b>${sub ? `${gap(4)}<small>${esc(sub)}</small>` : ''}</span>${mswitch(on)}</div>`;
  // T2-F6 (2026-12-08): câu phụ tiếng Việt như iPhone (PROP_DESC, bỏ "readiness" / "field"); "Cho phép tìm kiếm" chỉ với Văn bản / Tuỳ chọn (BR-48).
  const propItems = [
    ['Bắt buộc', req, PROP_DESC['Bắt buộc']],
    ...(type === 'text' || type === 'singleSelect' ? [['Cho phép tìm kiếm', edit, PROP_DESC['Cho phép tìm kiếm']]] : []),
    ...(type === 'singleSelect' || type === 'boolean' ? [['Cho phép lọc', edit, PROP_DESC['Cho phép lọc']]] : []),
    ['Hiển thị trên danh sách sản phẩm', edit, PROP_DESC['Hiển thị trên danh sách sản phẩm']],
  ];
  const props = propItems.map(([l, on, sub]) => prow(l, on, sub)).join('<hr class="t2-divider">');
  const info = `${field({ label: 'Tên trường', control: input({ value: edit || kind === 'select' ? 'Dạng bào chế' : '', hint: 'Nhập tên trường' }) })}${gap(16)}
    ${field({ label: 'Kiểu dữ liệu', control: select({ value: TYPE_SELECT[type] }) })}${warn ? `${gap(8)}${warn}` : ''}${gap(16)}
    ${field({ label: 'Nhóm', control: input({ value: 'Thông tin dược', disabled: true }) })}`;
  const status = edit ? `<p class="t2-caps">TRẠNG THÁI</p>${gap(12)}<div class="t2-propbox">${prow('Đang dùng', true)}</div>` : '';
  return { edit, info, opts, props: `<p class="t2-caps">THUỘC TÍNH</p>${gap(12)}<div class="t2-propbox">${props}</div>`, propItems, status };
}

/**
 * SP-17 tạo / sửa trường iPhone (chốt Impeccable Live 2026-12-03): câu "Trong nhóm 💊 Thông tin dược" thay ô Nhóm bị khoá; Tên (T2-F6: bỏ Mô tả);
 * "Kiểu dữ liệu" là 5 ô có ký hiệu (chọn: viền xanh 2; đã có dữ liệu: các ô mờ + 🔒 câu vàng); [Tùy chọn]; "Thuộc tính" khối công tắc, mỗi dòng có câu giải thích;
 * [sửa: "Trạng thái" dòng "Đang dùng" + công tắc]. Mỗi phần cách 20.
 */
const FIELD_TYPES = [['text', 'Aa', 'Văn bản'], ['number', '123', 'Số'], ['singleSelect', '☰', 'Tuỳ chọn'], ['boolean', '◐', 'Có / không'], ['date', '📅', 'Ngày']];
export const PROP_DESC = {
  'Bắt buộc': 'Sản phẩm thiếu trường này sẽ chưa sẵn sàng bán.',
  'Cho phép tìm kiếm': 'Tìm sản phẩm theo giá trị của trường.',
  'Cho phép lọc': 'Lọc danh sách sản phẩm theo trường này.',
  'Hiển thị trên danh sách sản phẩm': 'Hiện cạnh tên sản phẩm trong danh sách (giới hạn số trường).',
};
export function upsertFieldPage(kind, v) {
  const { edit, opts, propItems } = upsertFieldParts(kind);
  const type = kind === 'select' || edit ? 'singleSelect' : 'text';
  const locked = kind === 'locked';
  const sec = (x) => `<section class="t2fq-sec">${x}</section>`;
  const lab = (t) => `<p class="t2fq-lab">${esc(t)}</p>`;
  const sw = (on) => mswitch(on);
  const info = `${field({ label: 'Tên trường', control: input({ value: edit || kind === 'select' ? 'Dạng bào chế' : '', hint: 'Ví dụ: Dạng bào chế' }) })}`;
  const warn = locked ? `<p class="t2fq-warn">${icon('lock')}<span>Không đổi được kiểu dữ liệu do đã có dữ liệu.</span></p>` : kind === 'edit' ? `<p class="t2fq-warn">${icon('info')}<span>Đổi kiểu dữ liệu có thể ảnh hưởng dữ liệu đã nhập.</span></p>` : '';
  const types = `${lab('Kiểu dữ liệu')}<div class="t2fq-types${locked ? ' is-locked' : ''}">${FIELD_TYPES.map(([k, g, t]) => `<span class="${k === type ? 'is-on' : ''}" role="radio" aria-checked="${k === type}"${locked ? ' aria-disabled="true"' : ''}><i>${g}</i>${esc(t)}</span>`).join('')}</div>${warn}`;
  const props = `${lab('Thuộc tính')}<ul class="t2fq-list">${propItems.map(([l, on]) => `<li><span class="t2fq-t"><b>${esc(l)}</b><small>${esc(PROP_DESC[l] ?? '')}</small></span>${sw(on)}</li>`).join('')}</ul>`;
  const status = edit ? sec(`${lab('Trạng thái')}<ul class="t2fq-list"><li><span class="t2fq-t"><b>Đang dùng</b></span>${sw(true)}</li></ul>`) : '';
  const body = `<div class="t2-subscroll t2fq"><p class="t2fq-ctx">Trong nhóm <b>💊 Thông tin dược</b></p>${sec(info)}${sec(types)}${opts ? sec(opts.replace(gap(24), '').replace(gap(12), '')) : ''}${sec(props)}${status}</div>`;
  return page(v, { title: edit ? 'Cấu hình trường' : 'Tạo trường thông tin', body, arrow: true, bottomBar: formBar({ enabled: kind === 'select' }) });
}

/** showVConfirmDialog → VConfirmDialog: Dialog bo 16, đệm 20, tiêu đề H3 w700 trái, câu, khe 24, Wrap phải "Hủy" | "Xác nhận" (cỡ nội dung, không đầy ngang). */
export const confirmDialog = () => `<div class="sh-scrim sh-scrim--dialog"><section class="t2-vconfirm" role="dialog" aria-modal="true" aria-label="Bật bắt buộc cho trường"><h2>Bật bắt buộc cho trường</h2>${gap(8)}<p>Sản phẩm chưa điền trường này sẽ chuyển sang "Thiếu dữ liệu". Dữ liệu hiện có không bị xoá.</p>${gap(24)}<div class="t2-vconfirm__btns">${button('Hủy', { variant: 'secondary' })}${button('Xác nhận')}</div></section></div>`;

/** Sheet "Tạm tắt …" (không tiêu đề sheet; tiêu đề tự vẽ H3 trong nội dung), "Huỷ" | "Tạm tắt" đỏ. */
const selfTitled = (title, text, primary) => `<div class="t2-lc t2-lc--top16"><h3 class="t2-h3">${esc(title)}</h3>${gap(12)}<p class="t2-sheettext">${esc(text)}</p>${gap(24)}<div class="t2-btnrow16">${button('Huỷ', { variant: 'secondary', full: true })}${button(primary, { full: true, tone: 'danger' })}</div></div>`;
export const groupDeactivateSheet = () => selfTitled('Tạm tắt nhóm này?', 'Nhóm đang có 4 trường (1 bắt buộc). Dữ liệu đã nhập trên sản phẩm sẽ được giữ lại. Nhóm sẽ không hiển thị khi tạo/sửa sản phẩm mới.', 'Tạm tắt');
export const fieldDeactivateSheet = () => selfTitled('Tạm tắt trường này?', 'Dữ liệu đã nhập trên sản phẩm sẽ được giữ lại. Trường sẽ không hiển thị khi tạo/sửa sản phẩm mới.', 'Tạm tắt');
/** UnsavedChangesConfirmSheet (sheet có tiêu đề "Thoát mà không lưu?"): câu + "Ở lại" | "Thoát" đỏ. */
export const unsavedSheet = () => `<div class="t2-lc"><p class="t2-sheettext">Thay đổi chưa lưu sẽ bị mất.</p>${gap(24)}<div class="t2-btnrow16">${button('Ở lại', { variant: 'secondary', full: true })}${button('Thoát', { full: true, tone: 'danger' })}</div></div>`;

// ---------------------------------------------------------------- SP-18 khung giá cửa hàng

export const RULE = { list: 0.28, floor: 0.14 };

/**
 * StorePriceRuleSettingsPage: VPageScaffold("Giá sàn & Giá niêm yết", ‹). ListView đệm 16 / 16: [banner lỗi đỏ + "Thử lại"], thẻ giới thiệu (icon cửa hàng 44 surfaceBrand),
 * khe 20, thẻ "CẤU HÌNH HIỆN TẠI" | "✎ Sửa" (2 hàng: icon xu hướng lên xanh "+28.0%" / **xu hướng xuống đỏ "14.0%"**), khe 20, thẻ "Lưu ý" vàng, khe 16, thẻ "Lịch sử thay đổi" ›.
 */
/**
 * SP-18 iPhone (chốt Impeccable Live 2026-12-03): câu "Áp dụng cho mọi đơn vị chọn …" thay thẻ giới thiệu; một khối — hai tỷ lệ chữ lớn cạnh nhau
 * (niêm yết chữ xanh, sàn chữ đen, không tô đỏ) + dải "Ví dụ với Giá cơ sở 100.000 đ" (mono); nút chính "Sửa khung giá" đầy ngang; Lưu ý thành câu xám;
 * dòng "Lịch sử thay đổi" (icon 36 · "Sửa gần nhất …" · ›). Chưa cấu hình: "—" + câu hướng dẫn thay dải ví dụ.
 */
export function storeRulePage(kind, v) {
  if (kind === 'loading') return page(v, { title: 'Giá sàn & Giá niêm yết', body: spinner() });
  const rule = kind === 'empty' ? null : RULE;
  const [lv, fv] = ruleValues(rule);
  const errBanner = kind === 'error' ? `<div class="t2-errbanner">${icon('error')}<span>Đã xảy ra lỗi. Vui lòng thử lại.</span><button type="button" class="t2-ctabtn t2-ctabtn--plain">Thử lại</button></div>` : '';
  const intro = '<p class="t2rx-intro">Áp dụng cho mọi đơn vị chọn <b>“Theo khung giá cửa hàng”</b>, tính từ Giá cơ sở.</p>';
  const num = (l, val, sub) => `<div><small>${esc(l)}</small><strong>${esc(val)}</strong><span>${esc(sub)}</span></div>`;
  const base = 100000;
  const ex = rule
    ? `<div class="t2rx-ex"><p>Ví dụ với Giá cơ sở <b>${esc(money(base))}</b></p><dl><dt>Giá niêm yết</dt><dd>${esc(money(base * (1 + rule.list)))}</dd><dt>Giá sàn</dt><dd>${esc(money(base * (1 + rule.floor)))}</dd></dl></div>`
    : '<div class="t2rx-ex"><p class="t2rx-empty">Chưa cấu hình khung giá cửa hàng. Nhấn Sửa để thiết lập tỷ lệ lãi và giá sàn.</p></div>';
  const cfg = `<section class="t2rx-card${rule ? '' : ' is-empty'}"><div class="t2rx-nums">${num('Giá niêm yết', lv, 'Tỷ lệ lãi')}${num('Giá sàn', fv, 'Tỷ lệ sàn')}</div>${ex}</section>`;
  const note = '<p class="t2rx-note">Giá tự cập nhật khi đổi tỷ lệ. Không áp dụng cho đơn vị chọn “Tự động riêng theo cấu hình” hoặc “Nhập thủ công”.</p>';
  const [d, t] = RULE_HIST[0].at.split(' ');
  const histSub = rule ? `Sửa gần nhất ${d.split('-').reverse().join('/')} ${t}` : 'Xem các thay đổi khung giá cửa hàng';
  const hist = `<ul class="t2sx-list"><li><span class="t2sx-ic">${icon('history')}</span><span class="t2sx-t"><b>Lịch sử thay đổi</b><small>${esc(histSub)}</small></span><i class="t2sx-chev">${icon('chevronRight')}</i></li></ul>`;
  const body = `<div class="t2-subscroll t2rx">${errBanner}${intro}${cfg}${button('Sửa khung giá', { full: true })}${note}${hist}</div>`;
  return page(v, { title: 'Giá sàn & Giá niêm yết', body });
}

// ---------------------------------------------------------------- SP-19 sửa khung giá cửa hàng

/**
 * EditStorePriceRulePage: VPageScaffold("Chỉnh sửa khung giá", ‹). Banner vàng; mỗi tỉ lệ: nhãn bodyDefault w600, khe 8, Row[VTextFormField (**ô nhiều dòng**, minLines 2, chữ H4 w600,
 * hậu tố %, helperText) | khe 8 | cột 2 nút 36 ▲ ▼ (bước 0,1)], khe 4, **helperText lặp lại** bodySmall. "XEM TRƯỚC VỚI VÍ DỤ": ô giá cơ sở ví dụ 100.000 đ + giá dự kiến (sàn chữ đỏ).
 * Lưu → sheet "Áp dụng quy tắc lên sản phẩm đã có giá?".
 */
/**
 * SP-19 iPhone (chốt Impeccable Live 2026-12-03): câu "Áp dụng cho mọi đơn vị chọn … Tính theo % trên Giá cơ sở." (một lần); một khối 2 dòng —
 * tên + "Tỷ lệ lãi / sàn" · cụm − [28.0 %] + (nút 44); lỗi sàn > niêm yết: ô viền đỏ + câu đỏ dưới dòng. "Xem trước với ví dụ": ô Giá cơ sở + 2 giá dự kiến (mono).
 * Chân màn Huỷ | Lưu thay đổi (mờ tới khi sửa).
 */
const MINUS = '<svg class="icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" aria-hidden="true"><path d="M5 12h14"/></svg>';
export function storeRuleEditPage(kind, v) {
  const err = kind === 'error';
  const list = '28.0';
  const floor = err ? '35.0' : '14.0';
  const intro = '<p class="t2re-intro">Áp dụng cho mọi đơn vị chọn <b>“Theo khung giá cửa hàng”</b>. Tính theo % trên Giá cơ sở.</p>';
  const row = (l, sub, val, e) => `<li><div class="t2re-row"><span class="t2re-t"><b>${esc(l)}</b><small>${esc(sub)}</small></span><span class="t2re-stepper"><button type="button" class="t2re-step" aria-label="Giảm 0,1">${MINUS}</button><span class="t2re-num${e ? ' is-invalid' : ''}"><input type="text" value="${esc(val)}" inputmode="decimal" aria-label="${esc(l)}" aria-invalid="${!!e}"><i>%</i></span><button type="button" class="t2re-step" aria-label="Tăng 0,1">${icon('plus')}</button></span></div>${e ? `<p class="t2re-err">${esc(e)}</p>` : ''}</li>`;
  const rates = `<ul class="t2re-list">${row('Giá niêm yết', 'Tỷ lệ lãi', list, null)}${row('Giá sàn', 'Tỷ lệ sàn', floor, err ? 'Giá sàn không được lớn hơn giá niêm yết.' : null)}</ul>`;
  const base = 100000;
  const prev = `<p class="t2re-h">Xem trước với ví dụ</p><section class="t2re-card"><b class="t2re-lab">Giá cơ sở (ví dụ)</b>${input({ value: '100.000', suffix: suffixText('đ') })}<dl class="t2re-dl"><dt>Giá niêm yết (dự kiến)</dt><dd class="is-brand">${esc(money(base * (1 + Number(list) / 100)))}</dd><dt>Giá sàn (dự kiến)</dt><dd>${esc(money(base * (1 + Number(floor) / 100)))}</dd></dl></section>`;
  const body = `<div class="t2-subscroll t2re">${intro}${rates}${prev}</div>`;
  return page(v, { title: 'Chỉnh sửa khung giá', body, bottomBar: formBar({ enabled: !err && kind !== 'default' }) });
}
/** StorePriceRuleSaveConfirmSheet (không tiêu đề sheet): tiêu đề tự vẽ + câu + "Hủy" | "Áp dụng". */
export const ruleSaveSheet = () => `<div class="t2-lc t2-lc--top16"><h3 class="t2-h3">Áp dụng quy tắc lên sản phẩm đã có giá?</h3>${gap(12)}<p class="t2-sheettext">Thay đổi tỷ lệ lãi/sàn sẽ tự động áp dụng và cập nhật lại giá bán cho toàn bộ sản phẩm đang sử dụng "Khung giá cửa hàng".</p>${gap(24)}<div class="t2-btnrow16">${button('Hủy', { variant: 'secondary', full: true })}${button('Áp dụng', { full: true })}</div></div>`;

// ---------------------------------------------------------------- SP-20 lịch sử khung giá cửa hàng

export const RULE_HIST = [
  // T2-F6 (2026-12-08): người làm hiện tên (TH-02 US-06.5 AC-01), không còn 8 ký tự UUID.
  { at: '2026-11-20 15:30', current: true, actor: 'Lan Anh', list: [0.25, 0.28], floor: [0.12, 0.14] },
  { at: '2026-11-02 09:10', actor: 'Minh Tuấn', list: [0.2, 0.25], floor: [0.1, 0.12] },
  { at: '2026-10-15 08:00', actor: 'Lan Anh', list: [null, 0.2], floor: [null, 0.1] },
];

/**
 * StorePriceRuleChangeHistoryPage: VPageScaffold("Lịch sử thay đổi", ‹ — cùng tiêu đề với SP-22, không ghi của gì). Banner vàng "Lịch sử chỉ ghi nhận …";
 * thẻ (bo 12, đệm 16): ngày bold | nhãn "Hiện tại"; "Bởi: 3f9a2c1b"; "Giá niêm yết  +28.0%" + "(+25.0% → +28.0%)" nhỏ phải; "Giá sàn  14.0%" + "(12.0% → 14.0%)".
 * Rỗng: icon lịch sử + "Chưa có lịch sử thay đổi". Lỗi: một dòng chữ xám.
 */
export function ruleHistoryPage(kind, v) {
  let body;
  if (kind === 'loading') body = spinner();
  else if (kind === 'error') body = center('<p class="t2-centertext">Đã xảy ra lỗi. Vui lòng thử lại.</p>');
  else {
    // iPhone (chốt Impeccable Live 2026-12-03): nhóm theo tháng ("Tháng 11/2026"), mỗi nhóm một khối dòng — cột ngày (dd/MM đậm + giờ) ·
    // "Niêm yết 25.0% → 28.0%" / "Sàn 12.0% → 14.0%" (lần đầu chỉ giá mới) / "Bởi: …"; nhãn "Hiện tại" dưới giờ; câu thông tin chữ xám ở cuối.
    const note = '<p class="t2rh-note">Chỉ ghi nhận các thay đổi khung giá cửa hàng.</p>';
    const pc = (r, plus) => `${plus ? '+' : ''}${pct1(r)}%`;
    const line = (l, p, plus) => `<span class="t2rh-line"><span>${l}</span><b>${p[0] == null ? '' : `${pc(p[0], plus)} → `}${pc(p[1], plus)}</b></span>`;
    const row = (e) => {
      const [d, t] = e.at.split(' ');
      const [y, m, dd] = d.split('-');
      return `<li><span class="t2rh-when"><b>${dd}/${m}</b><small>${t}</small>${e.current ? '<em class="t2rh-cur">Hiện tại</em>' : ''}</span><span class="t2rh-main">${line('Niêm yết', e.list, true)}${line('Sàn', e.floor, false)}<small>Bởi: ${esc(e.actor)}</small></span></li>`;
    };
    if (kind === 'empty') {
      body = `<div class="t2-histlist">${center(`<div class="t2-histstate is-empty">${icon('history')}${gap(16)}<p>Chưa có lịch sử thay đổi</p></div>`)}</div>`;
    } else {
      const months = [];
      for (const e of RULE_HIST) {
        const [y, m] = e.at.split('-');
        const k = `Tháng ${m}/${y}`;
        const g = months.find((x) => x[0] === k);
        if (g) g[1].push(e); else months.push([k, [e]]);
      }
      body = `<div class="t2-subscroll t2rh">${months.map(([k, es]) => `<p class="t2rh-h">${k}</p><ul class="t2rh-list">${es.map(row).join('')}</ul>`).join('')}${note}</div>`;
    }
  }
  return page(v, { title: 'Lịch sử thay đổi', body });
}

```

#### Nhánh Cài đặt của main.js — `app/main.js:243-290`

```js
  } else if (['settings', 'store-rule', 'cf-groups', 'cf-group'].includes(v.screen) && v.width >= WIDE) {
    // Web (chốt Live 2026-12-01): trang thiết lập hai cột trong khung (thanh bên); cột phải mở nội dung mục, không nút ‹.
    const right = v.screen === 'cf-groups' ? groupsWebBody(v.state) : v.screen === 'cf-group' ? groupDetailWebBody(v.state) : storeRuleWebBody(v.screen === 'store-rule' ? v.state : 'default');
    const t = v.screen === 'store-rule' && v.state === 'error' ? toast('danger', 'Lỗi', 'Đã xảy ra lỗi. Vui lòng thử lại.', { bottom: 24, left: v.width - 460, width: 460 }) : '';
    return renderShell({ device: v.device, width: v.width, height: v.height, location: '/more/product-settings', inShell: true, tabBar: false, orgName: 'Mosaic Retail Demo', overlay: t }, `<div class="t2-area">${settingsWebPage(v.screen.startsWith('cf-') ? 1 : 0, right, v.width < DESKTOP)}</div>`);
  } else if (v.screen === 'settings') page = settingsPage(v);
  else if (v.screen === 'cf-groups') page = groupsPage(v.state, v);
  else if (v.screen === 'cf-group') page = groupDetailPage(v.state, v);
  else if (v.screen === 'upsert-group' && v.width >= WIDE) {
    // Web (chốt Live 2026-12-01): hộp thoại 600 trên trang thiết lập (danh sách nhóm khi tạo, chi tiết nhóm khi sửa); sheet xác nhận chồng lên trên.
    const kind = v.state === 'create' ? 'create' : v.state === 'leave' ? 'create-dirty' : 'edit';
    const P = upsertGroupParts(kind);
    const back = kind === 'edit' ? groupDetailWebBody('loaded') : groupsWebBody('loaded');
    const conf = v.state === 'deactivate' ? sheet(groupDeactivateSheet(), { label: 'Tạm tắt nhóm này?' }) : v.state === 'leave' ? sheet(unsavedSheet(), { title: 'Thoát mà không lưu?' }) : '';
    overlay = `${formDialog({ title: P.edit ? 'Sửa nhóm thông tin' : 'Tạo nhóm thông tin', name: '', groups: [upsertGroupWebBody(P)], enabled: kind === 'create-dirty', cls: 't2fd--600' })}${conf}`;
    return renderShell({ device: v.device, width: v.width, height: v.height, location: '/more/product-settings', inShell: true, tabBar: false, orgName: 'Mosaic Retail Demo', overlay }, `<div class="t2-area">${settingsWebPage(1, back, v.width < DESKTOP)}</div>`);
  } else if (v.screen === 'upsert-group') {
    page = upsertGroupPage(v.state === 'create' ? 'create' : v.state === 'leave' ? 'create-dirty' : 'edit', v);
    if (v.state === 'deactivate') overlay = sheet(groupDeactivateSheet(), { label: 'Tạm tắt nhóm này?' });
    if (v.state === 'leave') overlay = sheet(unsavedSheet(), { title: 'Thoát mà không lưu?' });
  } else if (v.screen === 'upsert-field' && v.width >= WIDE) {
    // Web (chốt Live 2026-12-01): hộp thoại 600 xếp dọc trên chi tiết nhóm (dòng phụ = tên nhóm); hộp xác nhận chồng lên trên.
    const kind = v.state === 'required-confirm' ? 'select' : v.state === 'deactivate' ? 'edit' : v.state;
    const P = upsertFieldParts(kind);
    const conf = v.state === 'required-confirm' ? confirmDialog() : v.state === 'deactivate' ? sheet(fieldDeactivateSheet(), { label: 'Tạm tắt trường này?' }) : '';
    const body = `<div class="t2uf">${P.info}${P.opts}<div class="t2uf-sec">${propChips(P.propItems)}</div>${P.status ? `<div class="t2uf-sec">${P.status}</div>` : ''}</div>`;
    overlay = `${formDialog({ title: P.edit ? 'Cấu hình trường' : 'Tạo trường thông tin', name: 'Thông tin dược', groups: [body], enabled: kind === 'select', cls: 't2fd--600' })}${conf}`;
    return renderShell({ device: v.device, width: v.width, height: v.height, location: '/more/product-settings', inShell: true, tabBar: false, orgName: 'Mosaic Retail Demo', overlay }, `<div class="t2-area">${settingsWebPage(1, groupDetailWebBody('loaded'), v.width < DESKTOP)}</div>`);
  } else if (v.screen === 'upsert-field') {
    page = upsertFieldPage(v.state === 'required-confirm' ? 'select' : v.state === 'deactivate' ? 'edit' : v.state, v);
    if (v.state === 'required-confirm') overlay = confirmDialog();
    if (v.state === 'deactivate') overlay = sheet(fieldDeactivateSheet(), { label: 'Tạm tắt trường này?' });
  } else if (v.screen === 'store-rule') {
    page = storeRulePage(v.state, v);
    if (v.state === 'error') page = `<div class="t2-area">${page}${toast('danger', 'Lỗi', 'Đã xảy ra lỗi. Vui lòng thử lại.', { bottom: 14 + (v.device === 'iphone' ? 34 : 0) })}</div>`;
  } else if (v.screen === 'store-rule-edit' && v.width >= WIDE) {
    // Web (chốt Live 2026-12-01): hộp thoại 600 trên SP-18 (cột phải trang thiết lập); hộp "Áp dụng quy tắc…" chồng lên trên.
    const kind = v.state === 'confirm' ? 'dirty' : v.state;
    const conf = v.state === 'confirm' ? sheet(ruleSaveSheet(), { label: 'Áp dụng quy tắc' }) : '';
    overlay = `${formDialog({ title: 'Chỉnh sửa khung giá', name: '', groups: [storeRuleEditWebBody(kind)], enabled: kind !== 'error' && kind !== 'default', cls: 't2fd--600' })}${conf}`;
    return renderShell({ device: v.device, width: v.width, height: v.height, location: '/more/product-settings', inShell: true, tabBar: false, orgName: 'Mosaic Retail Demo', overlay }, `<div class="t2-area">${settingsWebPage(0, storeRuleWebBody('default'), v.width < DESKTOP)}</div>`);
  } else if (v.screen === 'store-rule-edit') {
    page = storeRuleEditPage(v.state === 'confirm' ? 'dirty' : v.state, v);
    if (v.state === 'confirm') overlay = sheet(ruleSaveSheet(), { label: 'Áp dụng quy tắc' });
  } else if (v.screen === 'store-rule-history' && v.width >= WIDE) {
    // Web (chốt Live 2026-12-01): hộp thoại bảng 760 trên SP-18 (cột phải trang thiết lập).
    return renderShell({ device: v.device, width: v.width, height: v.height, location: '/more/product-settings', inShell: true, tabBar: false, orgName: 'Mosaic Retail Demo', overlay: ruleHistoryDialog(v.state) }, `<div class="t2-area">${settingsWebPage(0, storeRuleWebBody('default'), v.width < DESKTOP)}</div>`);
  } else if (v.screen === 'store-rule-history') page = ruleHistoryPage(v.state, v);
```

#### CSS dùng chung (đợt 4) — `styles/t2.css:507-615`

```css
/* ================================================ đợt 4 — Cài đặt sản phẩm */
.t2-card--p1614 { padding: 14px 16px; }
.t2-setitem { display: flex; align-items: center; gap: 12px; font-size: 20px; color: var(--c45-v2-text-secondary); }
.t2-setitem > span:not(.t2-ibox) { flex: 1; min-width: 0; display: flex; flex-direction: column; }
.t2-setitem b { font-size: var(--sh-fs-md); line-height: 20px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t2-setitem span span { font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t2-ibox--plainbrand { background: var(--c45-v2-surface-default); color: var(--c45-v2-action-primary-default); }
.t2-icon-btn--brand { color: var(--c45-v2-action-primary-default); }
.t2-icon-btn--danger { color: var(--c45-v2-text-danger); }
.t2-setlist { flex: 1; min-height: 0; overflow-y: auto; display: flex; flex-direction: column; padding: 12px 16px; }
.t2-setscroll { flex: 1; min-height: 0; overflow-y: auto; display: flex; flex-direction: column; }
.t2-warnhint { display: flex; align-items: flex-start; gap: 8px; padding: 12px; border: 1px solid rgb(147 90 10 / .3); border-radius: var(--c45-v2-radius-input); background: var(--c45-v2-surface-warning); font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-warning); }
.t2-warnhint > .icon { flex: 0 0 auto; font-size: 20px; }
.t2-warnhint strong { font-weight: 700; }
.t2-gripinline { display: inline-grid; vertical-align: middle; font-size: 16px; color: var(--c45-v2-text-muted); }
.t2-grip { display: grid; flex: 0 0 auto; font-size: 24px; color: var(--c45-v2-text-muted); cursor: grab; }
.t2-grip--16 { font-size: 16px; }
.t2-grprow { display: flex; align-items: center; gap: 12px; }
.t2-grprow__text { flex: 1; min-width: 0; display: flex; flex-direction: column; }
.t2-grprow__head { display: flex; align-items: center; gap: 8px; }
.t2-grprow__head b { flex: 1; min-width: 0; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; font-size: var(--sh-fs-md); line-height: 20px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t2-grprow__head--start b { flex: 0 1 auto; }
.t2-grprow__head b.is-off { color: var(--c45-v2-text-secondary); }
.t2-grprow small { font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t2-chev-muted { display: grid; font-size: 24px; color: var(--c45-v2-text-muted); }
.t2-req { font-style: normal; margin-left: -4px; font-size: var(--sh-fs-md); line-height: 20px; font-weight: 600; color: var(--c45-v2-text-danger); }
.t2-pill { padding: 2px 8px; border-radius: 999px; background: var(--c45-v2-surface-canvas); font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 600; color: var(--c45-v2-text-muted); }
.t2-pill.is-on { background: var(--c45-v2-surface-success); color: var(--c45-v2-action-primary-default); }
.t2-pill--xs { padding: 2px 6px; font-style: normal; font-size: var(--sh-fs-xs); line-height: 18px; }
.t2-grpstatus { display: flex; align-items: center; gap: 8px; padding: 12px 16px; }
.t2-grpstatus small { font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t2-grphead { display: flex; align-items: center; justify-content: space-between; padding: 12px 16px; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 600; color: var(--c45-v2-text-secondary); }
.t2-addtext { display: inline-flex; align-items: center; gap: 4px; padding: 0; border: 0; background: transparent; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 600; color: var(--c45-v2-action-primary-default); cursor: pointer; }
.t2-addtext .icon { font-size: 16px; }
.t2-pad16x { padding: 0 16px; }
.t2-mb12 { margin-bottom: 12px; }
.t2-fieldempty { display: flex; flex-direction: column; align-items: center; padding: 40px 16px; border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-card); background: var(--c45-v2-surface-default); text-align: center; }
.t2-fieldempty__ic { display: grid; padding: 12px; border-radius: 12px; background: var(--c45-v2-surface-success); color: var(--c45-v2-action-primary-default); font-size: 32px; }
.t2-fieldempty b { font-size: var(--sh-fs-md); line-height: 20px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t2-fieldempty p { margin: 0; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t2-histstate.is-muted64 { font-size: 64px; color: var(--c45-v2-text-muted); }
.t2-bodyb { font-size: var(--sh-fs-md); line-height: 22px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t2-iconpick { display: flex; align-items: flex-start; gap: 12px; }
.t2-iconpick__big { display: grid; place-items: center; flex: 0 0 56px; width: 56px; height: 56px; border: 1px solid var(--c45-v2-border-default); border-radius: 12px; background: var(--c45-v2-surface-default); font-size: 28px; }
.t2-emojigrid { display: grid; grid-template-columns: repeat(8, 1fr); gap: 8px; }
.t2-emoji { display: grid; place-items: center; aspect-ratio: 1; border: 1px solid var(--c45-v2-border-default); border-radius: 8px; background: var(--c45-v2-surface-default); font-size: 20px; cursor: pointer; }
.t2-emoji.is-on { border-color: var(--c45-v2-action-primary-default); background: var(--c45-v2-surface-brand); }
.t2-switch--light { background: var(--c45-v2-border-strong); }
.t2-optshead { display: flex; align-items: center; justify-content: space-between; }
.t2-optshead b { font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 600; color: var(--c45-v2-text-secondary); }
.t2-textbtn-icon--fg { color: var(--c45-v2-action-primary-default); font-size: var(--sh-fs-md); }
.t2-optrow { display: flex; align-items: center; gap: 8px; margin-bottom: 8px; }
.t2-optrow .t2-input { flex: 1; }
.t2-optrow .t2-icon-btn { font-size: 24px; }
.t2-propbox { border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-card); background: var(--c45-v2-surface-default); }
.t2-proprow { display: flex; align-items: center; justify-content: space-between; gap: 8px; padding: 12px 16px; }
.t2-proprow > span:not(.t2-switch-hit) { flex: 1; min-width: 0; display: flex; flex-direction: column; }
.t2-proprow b { font-size: var(--sh-fs-md); line-height: 22px; font-weight: 500; color: var(--c45-v2-text-primary); }
.t2-proprow small { font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t2-vconfirm { width: calc(100% - 80px); max-width: 560px; padding: 20px; border-radius: var(--c45-v2-radius-sheet); background: var(--c45-v2-surface-default); box-shadow: var(--c45-v2-elevation-e4); }
.t2-vconfirm h2 { margin: 0; font-size: var(--sh-fs-h3); line-height: 26px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t2-vconfirm p { margin: 0; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t2-vconfirm__btns { display: flex; flex-wrap: wrap; justify-content: flex-end; gap: 8px; }
.t2-lc--top16 { padding-top: 16px; }
.t2-box12 { padding: 16px; border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-card); background: var(--c45-v2-surface-default); }
.t2-ruleinfo { display: flex; align-items: flex-start; gap: 12px; }
.t2-ruleinfo > span:not(.t2-ibox) { flex: 1; display: flex; flex-direction: column; }
.t2-ruleinfo b { font-size: var(--sh-fs-md); line-height: 20px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t2-ruleinfo span span { font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t2-ruleinfo strong { font-weight: 700; }
.t2-rulehead { display: flex; align-items: center; justify-content: space-between; font-size: var(--sh-fs-xs); line-height: 18px; font-weight: 600; letter-spacing: .5px; color: var(--c45-v2-text-secondary); }
.t2-editlink { display: inline-flex; align-items: center; gap: 4px; padding: 4px 8px; border: 0; background: transparent; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 500; color: var(--c45-v2-action-primary-default); cursor: pointer; }
.t2-editlink .icon { font-size: 16px; }
.t2-rulerow { display: flex; align-items: center; gap: 12px; }
.t2-rulerow > span:nth-child(2) { flex: 1; display: flex; flex-direction: column; }
.t2-rulerow b { font-size: var(--sh-fs-md); line-height: 22px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t2-rulerow small { font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t2-rulerow strong { font-size: var(--sh-fs-h3); line-height: 26px; font-weight: 700; }
.t2-rulerow__ic { display: grid; place-items: center; width: 40px; height: 40px; border-radius: 12px; font-size: 20px; }
.t2-rulerow__ic.is-up { background: var(--c45-v2-surface-success); color: var(--c45-v2-action-primary-default); }
.t2-rulerow__ic.is-down { background: var(--c45-v2-surface-danger); color: var(--c45-v2-text-danger); }
.is-up { color: var(--c45-v2-action-primary-default); }
.is-down { color: var(--c45-v2-text-danger); }
.t2-pricerow b.is-up, .t2-pricerow b.is-down { font-weight: 700; }
.t2-pricerow b.is-up { color: var(--c45-v2-action-primary-default); }
.t2-pricerow b.is-down { color: var(--c45-v2-text-danger); }
.t2-pad12y { padding: 12px 0; }
.t2-notewarn { border-color: rgb(147 90 10 / .3); background: var(--c45-v2-surface-warning); }
.t2-notewarn__head { display: flex; align-items: center; gap: 8px; font-size: 18px; color: var(--c45-v2-text-warning); }
.t2-notewarn__head b { font-size: var(--sh-fs-md); line-height: 22px; font-weight: 600; }
.t2-dotrow { display: flex; align-items: flex-start; gap: 8px; padding-left: 2px; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-primary); }
.t2-dotrow i { flex: 0 0 6px; width: 6px; height: 6px; margin-top: 7px; border-radius: 50%; background: currentColor; }
.t2-dotrow strong { font-weight: 700; }
.t2-errbanner { display: flex; align-items: flex-start; gap: 8px; padding: 12px; border: 1px solid rgb(181 50 50 / .3); border-radius: var(--c45-v2-radius-card); background: var(--c45-v2-surface-danger); font-size: 18px; color: var(--c45-v2-text-danger); }
.t2-errbanner > span { flex: 1; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; }
.t2-ctabtn--plain { color: var(--c45-v2-action-primary-default); font-size: var(--sh-fs-md); }
.t2-steprow { display: flex; align-items: flex-start; gap: 8px; }
.t2-steprow__field { flex: 1; min-width: 0; display: flex; flex-direction: column; }
.t2-textarea--num { align-items: flex-start; gap: 4px; }
.t2-textarea--num textarea { font-size: var(--sh-fs-md); line-height: 22px; font-weight: 600; }
.t2-helper { margin-top: 4px; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t2-stepbtns { display: flex; flex-direction: column; }
.t2-stepbtns > span { display: grid; place-items: center; width: 36px; height: 36px; border: 1px solid var(--c45-v2-border-default); border-radius: 8px; background: var(--c45-v2-surface-default); font-size: 20px; color: var(--c45-v2-text-secondary); }
.t2-caps2 { font-size: var(--sh-fs-xs); line-height: 18px; font-weight: 600; letter-spacing: .5px; color: var(--c45-v2-text-secondary); }
.t2-hist--rule small { font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t2-right { text-align: right; }
.t2-curchip { padding: 2px 8px; border-radius: 999px; background: var(--c45-v2-surface-brand); font-size: var(--sh-fs-xs); line-height: 18px; font-weight: 600; color: var(--c45-v2-action-primary-default); }
.t2-pad32y { padding: 32px 0; }

```

#### CSS web — `styles/t2.css:963-1123`

```css
/* SP-14 cài đặt sản phẩm web (settings-web.js, chốt Impeccable Live 2026-12-01): trang thiết lập hai cột */
.t2st2 { flex-direction: row; }
.t2st-nav { flex: 0 0 300px; display: flex; flex-direction: column; gap: 4px; padding: 24px 16px; border-right: 1px solid var(--c45-v2-border-default); background: var(--c45-v2-surface-default); }
.t2st-nav h1 { margin: 0; padding: 0 8px 12px; font-size: 28px; line-height: 40px; font-weight: 700; letter-spacing: -0.5px; color: var(--c45-v2-text-primary); }
.t2st-nav__i { display: flex; align-items: flex-start; gap: 12px; width: 100%; padding: 10px 12px; border: 0; border-radius: var(--c45-v2-radius-button); background: transparent; font: inherit; text-align: left; cursor: pointer; }
.t2st-nav__i:hover { background: var(--c45-v2-neutral-50); }
.t2st-nav__i:focus-visible { outline: 2px solid var(--c45-v2-focus-ring); outline-offset: 2px; }
.t2st-nav__i.is-on { background: var(--c45-v2-surface-brand); }
.t2st-nav__ic { display: grid; place-items: center; flex: 0 0 36px; width: 36px; height: 36px; border-radius: var(--c45-v2-radius-input); background: var(--c45-v2-surface-canvas); color: var(--c45-v2-text-secondary); font-size: 18px; }
.t2st-nav__i.is-on .t2st-nav__ic { background: var(--c45-v2-surface-default); color: var(--c45-v2-action-primary-default); }
.t2st-nav__i > span:last-child { flex: 1; min-width: 0; display: flex; flex-direction: column; }
.t2st-nav__i b { font-size: var(--sh-fs-md); line-height: 22px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t2st-nav__i.is-on b { color: var(--c45-v2-text-brand); }
.t2st-nav__i small { font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t2st2-main { flex: 1; min-width: 0; min-height: 0; display: flex; flex-direction: column; }
.t2st2-main .t2-appbar__back, .t2st2-main .t2-appbar__lead { display: none; }
/* SP-15 nhóm & trường web (settings-web.js groupsWebBody, chốt Live 2026-12-01): bảng */
.t2gr { flex: 1; min-height: 0; overflow-y: auto; padding: 24px 32px 32px; }
.t2gr button { font-family: inherit; }
.t2gr-head { display: flex; align-items: center; justify-content: space-between; gap: 12px; min-height: 40px; margin-bottom: 4px; }
.t2gr-head h2 { margin: 0; font-size: 22px; line-height: 32px; font-weight: 700; letter-spacing: -0.3px; color: var(--c45-v2-text-primary); }
.t2gr-add { height: 40px; }
.t2gr-hint { display: flex; align-items: flex-start; gap: 8px; margin: 0 0 16px; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t2gr-hint > svg { flex: 0 0 auto; margin-top: 2px; width: 16px; height: 16px; }
.t2gr-gripi { display: inline-flex; vertical-align: -3px; font-style: normal; }
.t2gr-gripi svg { width: 14px; height: 14px; }
.t2gr-grip { display: grid; place-items: center; color: var(--c45-v2-text-muted); cursor: grab; font-size: 18px; }
.t2gr-table { border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-card); background: var(--c45-v2-surface-default); overflow: hidden; }
.t2gr-tr { display: grid; grid-template-columns: 28px minmax(0, 1fr) 200px 120px 24px; column-gap: 12px; align-items: center; min-height: 56px; padding: 0 12px; cursor: pointer; }
.t2gr-tr + .t2gr-tr { border-top: 1px solid var(--c45-v2-border-default); }
.t2gr-tr:not(.t2gr-tr--head):hover { background: var(--c45-v2-neutral-50); }
.t2gr-tr--head { min-height: 36px; background: var(--c45-v2-neutral-50); cursor: default; }
.t2gr-tr--head span { font-size: var(--sh-fs-xs); line-height: 18px; font-weight: 600; color: var(--c45-v2-text-secondary); }
.t2gr-name { display: flex; align-items: center; gap: 10px; min-width: 0; }
.t2gr-name i { font-style: normal; font-size: 18px; }
.t2gr-name b { font-size: var(--sh-fs-md); line-height: 22px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t2gr-tr.is-off .t2gr-name b { color: var(--c45-v2-text-secondary); }
.t2gr-meta { font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t2gr-chev { display: grid; color: var(--c45-v2-text-muted); font-size: 18px; }
.t2gr-state { display: flex; flex-direction: column; align-items: center; gap: 16px; padding: 64px 24px; text-align: center; }
.t2gr-state--empty { color: var(--c45-v2-text-muted); font-size: 64px; }
.t2gr-state p { margin: 0; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 500; color: var(--c45-v2-text-secondary); }
/* SP-16 chi tiết nhóm web (settings-web.js groupDetailWebBody, chốt Live 2026-12-01) */
.t2gd-crumb { margin: -8px 0 8px -8px; }
.t2gd-back { display: inline-flex; align-items: center; gap: 4px; height: 32px; padding: 0 8px 0 4px; border: 0; border-radius: var(--c45-v2-radius-button); background: transparent; font-size: var(--sh-fs-sm); font-weight: 600; color: var(--c45-v2-text-brand); cursor: pointer; }
.t2gd-back:hover { background: var(--c45-v2-surface-success); }
.t2gd-back svg { width: 16px; height: 16px; }
.t2gd-head { display: flex; align-items: center; gap: 14px; margin-bottom: 20px; }
.t2gd-emo { display: grid; place-items: center; flex: 0 0 48px; width: 48px; height: 48px; border-radius: var(--c45-v2-radius-icon-box); background: var(--c45-v2-surface-brand); font-size: 24px; }
.t2gd-head > div { flex: 1; min-width: 0; }
.t2gd-head h2 { margin: 0; font-size: 22px; line-height: 32px; font-weight: 700; letter-spacing: -0.3px; color: var(--c45-v2-text-primary); }
.t2gd-head p { display: flex; align-items: center; gap: 8px; margin: 2px 0 0; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t2gd-acts { display: flex; gap: 8px; }
.t2gd-btn { height: 40px; }
.t2gd-btn svg { width: 16px; height: 16px; }
.t2gd-caps { margin: 0 0 8px; }
.t2gd-tr { grid-template-columns: 28px minmax(0, 1fr) 120px minmax(0, 1.3fr) 96px 24px; }
.t2gd-flags { display: flex; flex-wrap: wrap; gap: 4px; }
.t2gd-flags em { padding: 1px 8px; border: 1px solid var(--c45-v2-border-default); border-radius: 999px; background: var(--c45-v2-surface-canvas); font-style: normal; font-size: var(--sh-fs-xs); line-height: 18px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t2gd-none { font-style: normal; color: var(--c45-v2-text-muted); }
.t2gd-empty { display: flex; flex-direction: column; align-items: center; gap: 8px; padding: 40px 16px; border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-card); background: var(--c45-v2-surface-default); text-align: center; }
.t2gd-empty__ic { display: grid; place-items: center; width: 56px; height: 56px; margin-bottom: 8px; border-radius: var(--c45-v2-radius-icon-box); background: var(--c45-v2-surface-success); color: var(--c45-v2-action-primary-default); font-size: 28px; }
.t2gd-empty b { font-size: var(--sh-fs-md); line-height: 20px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t2gd-empty p { margin: 0; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); }
/* SP-16 tạo / sửa nhóm web (settings-web.js upsertGroupWebBody, chốt Live 2026-12-01): hộp thoại gọn */
.t2ug-row { display: flex; gap: 12px; align-items: flex-end; }
.t2ug-ic { display: flex; flex-direction: column; gap: 6px; }
.t2ug-big { display: grid; place-items: center; width: 56px; height: 44px; padding: 0; border: 1px solid var(--c45-v2-border-input); border-radius: var(--c45-v2-radius-input); background: var(--c45-v2-surface-default); font-size: 24px; cursor: pointer; }
.t2ug-big:focus-visible { outline: 2px solid var(--c45-v2-focus-ring); outline-offset: 2px; }
.t2ug-name { flex: 1; min-width: 0; }
.t2ug-hint { margin: 8px 0; }
.t2ug-grid { max-height: 112px; overflow-y: auto; margin-bottom: 16px; padding: 6px; border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-input); }
.t2ug-grid .t2-emojigrid { display: grid; grid-template-columns: repeat(10, 1fr); gap: 6px; }
.t2ug-grid .t2-emoji { width: auto; height: auto; aspect-ratio: 1; display: grid; place-items: center; border-radius: var(--c45-v2-radius-input); font-size: 18px; cursor: pointer; }
.t2ug-grid .t2-emoji:hover { background: var(--c45-v2-neutral-150); }
.t2ug-status { margin-top: 16px; }
.t2uf-sec { margin-top: 24px; }
/* SP-17 thuộc tính web (settings-web.js propChips, chốt Live 2026-12-01): nhóm chip bật / tắt */
.t2pp { display: flex; flex-wrap: wrap; gap: 8px; margin-top: 12px; }
.t2pp-chip { display: inline-flex; align-items: center; gap: 6px; height: 36px; padding: 0 14px 0 10px; border: 1px solid var(--c45-v2-border-strong); border-radius: 999px; background: var(--c45-v2-surface-default); font: inherit; font-size: var(--sh-fs-sm); font-weight: 600; color: var(--c45-v2-text-secondary); cursor: pointer; }
.t2pp-chip svg { width: 16px; height: 16px; }
.t2pp-chip:hover { border-color: var(--c45-v2-border-brand); color: var(--c45-v2-text-primary); }
.t2pp-chip:focus-visible { outline: 2px solid var(--c45-v2-focus-ring); outline-offset: 2px; }
.t2pp-chip.is-on { border-color: var(--c45-v2-border-brand); background: var(--c45-v2-surface-brand); color: var(--c45-v2-text-brand); }
.t2pp-notes { margin: 10px 0 0; padding-left: 18px; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); }
/* SP-18 khung giá cửa hàng web (settings-web.js storeRuleWebBody, chốt Live 2026-12-01) */
.t2sr { flex: 1; min-height: 0; overflow-y: auto; padding: 24px 32px 32px; }
.t2sr button { font-family: inherit; }
.t2sr :focus-visible { outline: 2px solid var(--c45-v2-focus-ring); outline-offset: 2px; }
.t2sr-err { margin-bottom: 16px; }
.t2sr-head { display: flex; align-items: flex-start; gap: 16px; margin-bottom: 24px; }
.t2sr-head > div { flex: 1; min-width: 0; }
.t2sr-head h2 { margin: 0; font-size: 22px; line-height: 32px; font-weight: 700; letter-spacing: -0.3px; color: var(--c45-v2-text-primary); }
.t2sr-head p { margin: 4px 0 0; max-width: 68ch; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t2sr-head strong, .t2sr-notes strong { color: var(--c45-v2-text-primary); font-weight: 600; }
.t2sr-edit { height: 40px; }
.t2sr-edit svg { width: 16px; height: 16px; }
.t2sr-caps { margin: 0 0 8px; }
.t2sr-emptynote { margin: 0 0 12px; }
.t2sr-tiles { display: grid; grid-template-columns: 1fr 1fr; gap: 12px; }
.t2sr-tile { display: grid; grid-template-columns: 40px 1fr; row-gap: 12px; column-gap: 12px; padding: 16px; border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-card); background: var(--c45-v2-surface-default); }
.t2sr-ic { display: grid; place-items: center; width: 40px; height: 40px; border-radius: var(--c45-v2-radius-icon-box); background: var(--c45-v2-surface-brand); color: var(--c45-v2-action-primary-default); font-size: 20px; }
.t2sr-tile__l { display: flex; flex-direction: column; }
.t2sr-tile__l b { font-size: var(--sh-fs-md); line-height: 22px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t2sr-tile__l small { font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t2sr-tile strong { grid-column: 1 / -1; font-size: 28px; line-height: 40px; font-weight: 700; letter-spacing: -0.5px; color: var(--c45-v2-text-primary); font-variant-numeric: tabular-nums; }
.t2sr-ex { display: flex; align-items: center; gap: 20px; margin-top: 12px; padding: 12px 16px; border: 1px dashed var(--c45-v2-border-strong); border-radius: var(--c45-v2-radius-card); color: var(--c45-v2-text-muted); font-size: 18px; }
.t2sr-ex span { display: flex; flex-direction: column; }
.t2sr-ex small { font-size: var(--sh-fs-xs); line-height: 18px; font-weight: 600; color: var(--c45-v2-text-secondary); }
.t2sr-ex b { font-size: var(--sh-fs-lg); line-height: 24px; font-weight: 700; color: var(--c45-v2-text-primary); font-variant-numeric: tabular-nums; }
.t2sr-notes { margin-top: 20px; }
.t2sr-notes b { display: flex; align-items: center; gap: 6px; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 700; color: var(--c45-v2-text-secondary); }
.t2sr-notes b svg { width: 16px; height: 16px; }
.t2sr-notes ul { margin: 6px 0 0; padding-left: 20px; font-size: var(--sh-fs-sm); line-height: 22px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t2sr-hist { display: flex; align-items: center; gap: 12px; width: 100%; margin-top: 20px; padding: 14px 16px; border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-card); background: var(--c45-v2-surface-default); text-align: left; color: var(--c45-v2-text-muted); font-size: 18px; cursor: pointer; }
.t2sr-hist:hover { background: var(--c45-v2-neutral-50); }
.t2sr-hist > svg:first-child { color: var(--c45-v2-action-primary-default); }
.t2sr-hist span { flex: 1; display: flex; flex-direction: column; }
.t2sr-hist b { font-size: var(--sh-fs-md); line-height: 22px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t2sr-hist small { font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); }
/* SP-19 chỉnh sửa khung giá web (settings-web.js storeRuleEditWebBody, chốt Live 2026-12-01) */
.t2re-info { display: flex; align-items: flex-start; gap: 8px; margin: 0 0 16px; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t2re-info svg { flex: 0 0 auto; width: 16px; height: 16px; margin-top: 2px; }
.t2re-info strong { color: var(--c45-v2-text-primary); font-weight: 600; }
.t2re-pair { display: grid; grid-template-columns: minmax(0, 1fr) minmax(0, 1fr); gap: 16px; align-items: start; }
.t2re-f { min-width: 0; display: flex; flex-direction: column; gap: 6px; }
.t2re-f small { font-size: var(--sh-fs-xs); line-height: 18px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t2re-f small.is-err { color: var(--c45-v2-text-danger); }
.t2re-in { display: flex; align-items: center; height: 48px; padding-left: 12px; border: 1px solid var(--c45-v2-border-input); border-radius: var(--c45-v2-radius-input); background: var(--c45-v2-surface-default); overflow: hidden; }
.t2re-in:focus-within { border-color: var(--c45-v2-action-primary-default); box-shadow: 0 0 0 3px var(--c45-v2-surface-success); }
.t2re-in.is-invalid { border-color: var(--c45-v2-border-danger); }
.t2re-in input { flex: 1; min-width: 0; border: 0; outline: 0; background: transparent; font: inherit; font-size: var(--sh-fs-h3); font-weight: 600; color: var(--c45-v2-text-primary); font-variant-numeric: tabular-nums; }
.t2re-in--money { height: 44px; }
.t2re-in--money input { font-size: var(--sh-fs-md); font-weight: 500; }
.t2re-suf { padding: 0 10px 0 4px; font-size: var(--sh-fs-md); font-weight: 500; color: var(--c45-v2-text-secondary); }
.t2re-step { display: flex; flex-direction: column; align-self: stretch; border-left: 1px solid var(--c45-v2-border-default); }
.t2re-step button { flex: 1; display: grid; place-items: center; width: 32px; padding: 0; border: 0; background: transparent; color: var(--c45-v2-text-secondary); font-size: 14px; cursor: pointer; }
.t2re-step button + button { border-top: 1px solid var(--c45-v2-border-default); }
.t2re-step button:hover { background: var(--c45-v2-neutral-150); color: var(--c45-v2-text-primary); }
.t2re-prev { margin-top: 20px; padding: 16px; border: 1px dashed var(--c45-v2-border-strong); border-radius: var(--c45-v2-radius-card); }
.t2re-base { display: flex; flex-direction: column; gap: 6px; margin: 12px 0; max-width: 260px; }
.t2re-prev dl { display: grid; grid-template-columns: 1fr auto; gap: 8px 16px; margin: 0; }
.t2re-prev dt { font-size: var(--sh-fs-md); line-height: 22px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t2re-prev dd { margin: 0; text-align: right; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 700; color: var(--c45-v2-text-primary); font-variant-numeric: tabular-nums; }
/* SP-20 lịch sử khung giá cửa hàng web (settings-web.js ruleHistoryDialog, chốt Live 2026-12-01) */
.t2rh-dlg { max-width: 760px; overflow: hidden; }
.t2rh-dlg button { font-family: inherit; }
.t2rh-body { min-height: 0; overflow-y: auto; padding: 20px 24px 24px; }
.t2rh-table { border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-card); background: var(--c45-v2-surface-default); overflow: hidden; }
.t2rh-tr { display: grid; grid-template-columns: minmax(0, 1.3fr) minmax(0, 1fr) minmax(0, 1fr) 100px; column-gap: 16px; align-items: center; min-height: 60px; padding: 8px 16px; }
.t2rh-tr + .t2rh-tr { border-top: 1px solid var(--c45-v2-border-default); }
.t2rh-tr--head { min-height: 36px; background: var(--c45-v2-neutral-50); }
.t2rh-tr--head span { font-size: var(--sh-fs-xs); line-height: 18px; font-weight: 600; color: var(--c45-v2-text-secondary); }
.t2rh-tr .is-num { text-align: right; }
.t2rh-at { display: flex; align-items: center; gap: 8px; }
.t2rh-at time { font-size: var(--sh-fs-md); line-height: 22px; font-weight: 600; color: var(--c45-v2-text-primary); font-variant-numeric: tabular-nums; }
.t2rh-cur { padding: 1px 8px; border-radius: 999px; background: var(--c45-v2-surface-brand); font-style: normal; font-size: var(--sh-fs-xs); line-height: 18px; font-weight: 600; color: var(--c45-v2-text-brand); }
.t2rh-v { display: flex; flex-direction: column; align-items: flex-end; }
.t2rh-v b { font-size: var(--sh-fs-md); line-height: 22px; font-weight: 700; color: var(--c45-v2-text-primary); font-variant-numeric: tabular-nums; }
.t2rh-v small { font-size: var(--sh-fs-xs); line-height: 18px; font-weight: 500; color: var(--c45-v2-text-secondary); font-variant-numeric: tabular-nums; }
.t2rh-who { font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); font-variant-numeric: tabular-nums; }
```

#### CSS iPhone — `styles/t2.css:1390-1545`

```css
/* SP-14 cài đặt sản phẩm iPhone (chốt Live 2026-12-03: một khối dòng) */
.t2sx-list { margin: 0; padding: 0; list-style: none; overflow: hidden; border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-card); background: var(--c45-v2-surface-default); }
.t2sx-list > li { position: relative; display: flex; align-items: center; gap: 12px; min-height: 64px; padding: 10px 8px 10px 14px; cursor: pointer; }
.t2sx-list > li + li::before { content: ''; position: absolute; top: 0; left: 62px; right: 0; border-top: 1px solid var(--c45-v2-border-default); }
.t2sx-ic { display: grid; place-items: center; flex: 0 0 36px; width: 36px; height: 36px; border-radius: 10px; background: var(--c45-v2-surface-brand); color: var(--c45-v2-text-brand); font-size: 18px; }
.t2sx-t { flex: 1; min-width: 0; display: flex; flex-direction: column; gap: 2px; }
.t2sx-t b { font-size: 15px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t2sx-t small { font-size: var(--sh-fs-xs); line-height: 17px; color: var(--c45-v2-text-secondary); }
.t2sx-chev { display: grid; font-size: 18px; color: var(--c45-v2-text-muted); }
/* SP-15 nhóm iPhone (chốt Live 2026-12-03: hai phần + khối dòng) */
.t2gx.t2-setlist { display: flex; flex-direction: column; }
.t2gx-h { margin: 0 4px 8px; font-size: var(--sh-fs-sm); font-weight: 700; color: var(--c45-v2-text-secondary); }
.t2gx-hint { display: flex; flex-wrap: wrap; align-items: center; gap: 2px; margin: 8px 4px 20px; font-size: var(--sh-fs-xs); line-height: 17px; color: var(--c45-v2-text-muted); }
.t2gx-hint svg { font-size: 14px; }
.t2gx-list { margin: 0; padding: 0; list-style: none; overflow: hidden; border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-card); background: var(--c45-v2-surface-default); }
.t2gx-list > li { display: flex; align-items: center; gap: 12px; min-height: 64px; padding: 10px 8px 10px 14px; cursor: pointer; }
.t2gx-list > li + li { border-top: 1px solid var(--c45-v2-border-default); }
.t2gx-list > li.is-off { padding-left: 16px; background: var(--c45-v2-neutral-50); }
.t2gx-list > li.is-off .t2gx-t b { opacity: 0.6; }
.t2gx-grip { display: grid; font-size: 18px; color: var(--c45-v2-text-muted); cursor: grab; }
.t2gx-t { flex: 1; min-width: 0; display: flex; flex-direction: column; gap: 2px; }
.t2gx-t b { font-size: 15px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t2gx-t small { font-size: var(--sh-fs-xs); line-height: 17px; color: var(--c45-v2-text-secondary); }
.t2gx-chev { display: grid; font-size: 18px; color: var(--c45-v2-text-muted); }
/* SP-16 chi tiết nhóm iPhone (chốt Live 2026-12-03: tóm tắt + khối dòng) */
.t2fx.t2-setscroll { display: flex; flex-direction: column; padding: var(--c45-v2-space-4) var(--c45-v2-space-4) 32px; }
.t2fx-sum { display: flex; align-items: center; gap: 12px; margin-bottom: 20px; padding: 12px 14px; border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-card); background: var(--c45-v2-surface-default); }
.t2fx-emo { display: grid; place-items: center; flex: 0 0 44px; width: 44px; height: 44px; border-radius: 10px; background: var(--c45-v2-neutral-50); font-size: 22px; }
.t2fx-pill { flex: 0 0 auto; padding: 2px 8px; border-radius: var(--c45-v2-radius-pill); background: var(--c45-v2-surface-success); font-size: var(--sh-fs-xs); font-weight: 600; color: var(--c45-v2-text-success); }
.t2fx-pill.is-off { background: var(--c45-v2-neutral-150); color: var(--c45-v2-text-secondary); }
.t2fx-bar { display: flex; align-items: center; justify-content: space-between; min-height: 40px; margin-bottom: 4px; }
.t2fx-h { margin: 0 4px; font-size: var(--sh-fs-sm); font-weight: 700; color: var(--c45-v2-text-secondary); }
.t2fx-add { display: inline-flex; align-items: center; gap: 4px; height: 40px; padding: 0 6px; border: 0; background: none; font: inherit; font-size: var(--sh-fs-sm); font-weight: 600; color: var(--c45-v2-text-brand); cursor: pointer; }
.t2fx-add svg { font-size: 16px; }
.t2fx-list { margin: 0; padding: 0; list-style: none; overflow: hidden; border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-card); background: var(--c45-v2-surface-default); }
.t2fx-list > li { display: flex; align-items: center; gap: 12px; min-height: 64px; padding: 10px 8px 10px 14px; cursor: pointer; }
.t2fx-list > li + li { border-top: 1px solid var(--c45-v2-border-default); }
.t2fx-list > li.is-off { padding-left: 16px; background: var(--c45-v2-neutral-50); }
.t2fx-list > li.is-off .t2fx-t > b { opacity: 0.6; }
.t2fx-grip { display: grid; font-size: 18px; color: var(--c45-v2-text-muted); cursor: grab; }
.t2fx-t { flex: 1; min-width: 0; display: flex; flex-direction: column; gap: 3px; }
.t2fx-t b { font-size: 15px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t2fx-t small { font-size: var(--sh-fs-xs); line-height: 17px; color: var(--c45-v2-text-secondary); }
.t2fx-req { font-style: normal; color: var(--c45-v2-text-danger); }
.t2fx-off { font-size: var(--sh-fs-xs); font-weight: 600; color: var(--c45-v2-text-muted); }
.t2fx-chev { display: grid; font-size: 18px; color: var(--c45-v2-text-muted); }
.t2fx-hint { display: flex; flex-wrap: wrap; align-items: center; gap: 2px; margin: 8px 4px 0; font-size: var(--sh-fs-xs); color: var(--c45-v2-text-muted); }
.t2fx-hint svg { font-size: 14px; }
/* SP-16 tạo / sửa nhóm iPhone (chốt Live 2026-12-03: xem trước + lưới 6 cột) */
.t2gq.t2-subscroll { gap: 20px; }
.t2gq-sec { display: flex; flex-direction: column; gap: 8px; }
.t2gq-sec .t2-field { margin: 0; }
.t2gq-lab { margin: 0 4px; font-size: var(--sh-fs-sm); font-weight: 700; color: var(--c45-v2-text-secondary); }
.t2gq-prev { display: flex; align-items: center; gap: 12px; padding: 12px 14px; border: 1px dashed var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-card); background: var(--c45-v2-surface-default); }
.t2gq-prev.is-set { border-style: solid; }
.t2gq-big { display: grid; place-items: center; flex: 0 0 44px; width: 44px; height: 44px; border: 1px solid var(--c45-v2-border-brand); border-radius: 10px; background: var(--c45-v2-surface-brand); font-size: 22px; }
.t2gq-prev > span:last-child { display: flex; flex-direction: column; }
.t2gq-prev b { font-size: 15px; font-weight: 600; color: var(--c45-v2-text-muted); }
.t2gq-prev.is-set b { color: var(--c45-v2-text-primary); }
.t2gq-prev small { font-size: var(--sh-fs-xs); color: var(--c45-v2-text-muted); }
.t2gq-grid { display: grid; grid-template-columns: repeat(6, 1fr); gap: 8px; padding: 12px; border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-card); background: var(--c45-v2-surface-default); }
.t2gq-grid span { display: grid; place-items: center; height: 44px; border: 1px solid var(--c45-v2-border-default); border-radius: 10px; background: var(--c45-v2-surface-default); font-size: 22px; cursor: pointer; }
.t2gq-grid span.is-on { border: 2px solid var(--c45-v2-action-primary-default); background: var(--c45-v2-surface-brand); }
/* SP-17 tạo / sửa trường iPhone (chốt Live 2026-12-03: ô kiểu dữ liệu + công tắc có giải thích) */
.t2fq.t2-subscroll { gap: 20px; }
.t2fq-sec { display: flex; flex-direction: column; gap: 12px; }
.t2fq-sec .t2-field { margin: 0; }
.t2fq-lab { margin: 0 4px -4px; font-size: var(--sh-fs-sm); font-weight: 700; color: var(--c45-v2-text-secondary); }
.t2fq-ctx { margin: 0 4px -8px; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
.t2fq-ctx b { font-weight: 600; color: var(--c45-v2-text-primary); }
.t2fq-types { display: grid; grid-template-columns: repeat(3, 1fr); gap: 8px; }
.t2fq-types span { display: flex; flex-direction: column; align-items: center; gap: 4px; padding: 10px 4px; border: 1px solid var(--c45-v2-border-default); border-radius: 10px; background: var(--c45-v2-surface-default); font-size: var(--sh-fs-sm); font-weight: 600; color: var(--c45-v2-text-primary); cursor: pointer; }
.t2fq-types span i { font-style: normal; font-size: 15px; font-weight: 700; color: var(--c45-v2-text-secondary); }
.t2fq-types span.is-on { border: 2px solid var(--c45-v2-action-primary-default); background: var(--c45-v2-surface-brand); color: var(--c45-v2-text-brand); }
.t2fq-types span.is-on i { color: var(--c45-v2-text-brand); }
.t2fq-types.is-locked span { cursor: not-allowed; opacity: 0.5; }
.t2fq-types.is-locked span.is-on { opacity: 1; border-color: var(--c45-v2-border-strong, var(--c45-v2-border-default)); background: var(--c45-v2-neutral-50); color: var(--c45-v2-text-primary); }
.t2fq-types.is-locked span.is-on i { color: var(--c45-v2-text-secondary); }
.t2fq-warn { display: flex; align-items: flex-start; gap: 6px; margin: -4px 4px 0; font-size: var(--sh-fs-xs); line-height: 17px; color: var(--c45-v2-text-warning); }
.t2fq-warn svg { flex: 0 0 auto; font-size: 15px; }
.t2fq-list { margin: 0; padding: 0; list-style: none; overflow: hidden; border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-card); background: var(--c45-v2-surface-default); }
.t2fq-list > li { display: flex; align-items: center; gap: 12px; min-height: 56px; padding: 8px 12px 8px 16px; }
.t2fq-list > li + li { border-top: 1px solid var(--c45-v2-border-default); }
.t2fq-t { flex: 1; min-width: 0; display: flex; flex-direction: column; gap: 2px; }
.t2fq-t b { font-size: 15px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t2fq-t small { font-size: var(--sh-fs-xs); line-height: 17px; color: var(--c45-v2-text-secondary); }

/* SP-18 khung giá cửa hàng iPhone (chốt Impeccable Live 2026-12-03): hai tỷ lệ chữ lớn + dải ví dụ, nút chính đầy ngang, Lưu ý thành câu xám. */
.t2rx.t2-subscroll { gap: 12px; }
.t2rx .t2-errbanner { margin-bottom: 4px; }
.t2rx-intro { margin: 0 4px; font-size: var(--sh-fs-sm); line-height: 20px; color: var(--c45-v2-text-secondary); }
.t2rx-intro b { font-weight: 600; color: var(--c45-v2-text-primary); }
.t2rx-card { overflow: hidden; border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-card); background: var(--c45-v2-surface-default); }
.t2rx-nums { display: grid; grid-template-columns: 1fr 1fr; }
.t2rx-nums > div { display: flex; flex-direction: column; gap: 2px; padding: 16px; }
.t2rx-nums > div + div { border-left: 1px solid var(--c45-v2-border-default); }
.t2rx-nums small { font-size: var(--sh-fs-sm); font-weight: 600; color: var(--c45-v2-text-secondary); }
.t2rx-nums strong { font-size: 28px; line-height: 40px; font-weight: 700; letter-spacing: -0.5px; font-variant-numeric: tabular-nums; color: var(--c45-v2-text-primary); }
.t2rx-nums > div:first-child strong { color: var(--c45-v2-text-brand); }
.t2rx-card.is-empty .t2rx-nums strong { color: var(--c45-v2-text-muted); }
.t2rx-nums span { font-size: var(--sh-fs-xs); color: var(--c45-v2-text-muted); }
.t2rx-ex { padding: 12px 16px 14px; border-top: 1px solid var(--c45-v2-border-default); background: var(--c45-v2-neutral-50); }
.t2rx-ex p { margin: 0 0 6px; font-size: var(--sh-fs-xs); color: var(--c45-v2-text-secondary); }
.t2rx-ex p.t2rx-empty { margin: 0; line-height: 17px; }
.t2rx-ex p b { font-family: 'JetBrains Mono', monospace; font-weight: 600; color: var(--c45-v2-text-primary); }
.t2rx-ex dl { display: grid; grid-template-columns: 1fr auto; row-gap: 4px; margin: 0; font-size: var(--sh-fs-sm); }
.t2rx-ex dt { color: var(--c45-v2-text-secondary); }
.t2rx-ex dd { margin: 0; font-family: 'JetBrains Mono', monospace; font-weight: 600; color: var(--c45-v2-text-primary); }
.t2rx > .t2-btn { margin-top: 4px; }
.t2rx-note { margin: 0 4px 8px; font-size: var(--sh-fs-xs); line-height: 17px; color: var(--c45-v2-text-secondary); }

/* SP-19 chỉnh sửa khung giá iPhone (chốt Impeccable Live 2026-12-03): khối 2 dòng có cụm − [n %] +, xem trước với ví dụ. */
.t2re.t2-subscroll { gap: 12px; }
.t2re-intro { margin: 0 4px; font-size: var(--sh-fs-sm); line-height: 20px; color: var(--c45-v2-text-secondary); }
.t2re-intro b { font-weight: 600; color: var(--c45-v2-text-primary); }
.t2re-h { margin: 8px 4px -4px; font-size: var(--sh-fs-sm); font-weight: 700; color: var(--c45-v2-text-secondary); }
.t2re-list { margin: 0; padding: 0; list-style: none; overflow: hidden; border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-card); background: var(--c45-v2-surface-default); }
.t2re-list > li { padding: 12px 12px 12px 14px; }
.t2re-list > li + li { border-top: 1px solid var(--c45-v2-border-default); }
.t2re-row { display: flex; align-items: center; gap: 10px; min-height: 48px; }
.t2re-t { flex: 1; min-width: 0; display: flex; flex-direction: column; gap: 2px; }
.t2re-t b { font-size: 15px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t2re-t small { font-size: var(--sh-fs-xs); line-height: 17px; color: var(--c45-v2-text-secondary); }
.t2re-stepper { display: flex; align-items: center; gap: 6px; }
.t2re-step { display: grid; place-items: center; width: 44px; height: 44px; padding: 0; border: 1px solid var(--c45-v2-border-strong); border-radius: var(--c45-v2-radius-input); background: var(--c45-v2-surface-default); color: var(--c45-v2-text-primary); font-size: 18px; cursor: pointer; }
.t2re-num { display: flex; align-items: center; justify-content: center; gap: 2px; width: 82px; height: 44px; border: 1px solid var(--c45-v2-border-input); border-radius: var(--c45-v2-radius-input); background: var(--c45-v2-surface-default); }
.t2re-num:focus-within { border-color: var(--c45-v2-action-primary-default); box-shadow: 0 0 0 3px var(--c45-v2-surface-success); }
.t2re-num input { width: 46px; padding: 0; border: 0; outline: 0; background: none; font: inherit; font-size: 17px; font-weight: 700; text-align: right; font-variant-numeric: tabular-nums; color: var(--c45-v2-text-primary); }
.t2re-num i { font-style: normal; font-size: var(--sh-fs-md); font-weight: 600; color: var(--c45-v2-text-secondary); }
.t2re-num.is-invalid { border-color: var(--c45-v2-text-danger); }
.t2re-num.is-invalid input { color: var(--c45-v2-text-danger); }
.t2re-err { margin: 8px 0 0; font-size: var(--sh-fs-sm); line-height: 20px; color: var(--c45-v2-text-danger); }
.t2re-card { padding: 16px; border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-card); background: var(--c45-v2-surface-default); }
.t2re-lab { display: block; margin-bottom: 8px; font-size: var(--sh-fs-md); font-weight: 600; color: var(--c45-v2-text-primary); }
.t2re-dl { display: grid; grid-template-columns: 1fr auto; row-gap: 8px; margin: 12px 0 0; font-size: var(--sh-fs-md); }
.t2re-dl dt { color: var(--c45-v2-text-secondary); }
.t2re-dl dd { margin: 0; font-family: 'JetBrains Mono', monospace; font-weight: 600; color: var(--c45-v2-text-primary); }
.t2re-dl dd.is-brand { color: var(--c45-v2-text-brand); }

/* SP-20 lịch sử khung giá cửa hàng iPhone (chốt Impeccable Live 2026-12-03): nhóm theo tháng, dòng ngày · cũ → mới · Hiện tại. */
.t2rh.t2-subscroll { gap: 12px; }
.t2rh-h { margin: 8px 4px -4px; font-size: var(--sh-fs-sm); font-weight: 700; color: var(--c45-v2-text-secondary); }
.t2rh-h:first-child { margin-top: 0; }
.t2rh-list { margin: 0; padding: 0; list-style: none; overflow: hidden; border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-card); background: var(--c45-v2-surface-default); }
.t2rh-list > li { display: flex; align-items: flex-start; gap: 14px; padding: 12px 14px; }
.t2rh-list > li + li { border-top: 1px solid var(--c45-v2-border-default); }
.t2rh-when { flex: 0 0 72px; align-items: flex-start; display: flex; flex-direction: column; gap: 2px; }
.t2rh-when b { font-size: 15px; font-weight: 700; font-variant-numeric: tabular-nums; color: var(--c45-v2-text-primary); }
.t2rh-when small { font-size: var(--sh-fs-xs); color: var(--c45-v2-text-secondary); }
.t2rh-main { flex: 1; padding: 0; min-width: 0; display: flex; flex-direction: column; gap: 3px; }
.t2rh-line { display: flex; gap: 8px; font-size: var(--sh-fs-md); }
.t2rh-line > span { flex: 0 0 64px; color: var(--c45-v2-text-secondary); }
.t2rh-line b { white-space: nowrap; font-weight: 600; font-variant-numeric: tabular-nums; color: var(--c45-v2-text-primary); }
.t2rh-main small { margin-top: 2px; font-size: var(--sh-fs-xs); color: var(--c45-v2-text-muted); }
.t2rh-cur { margin-top: 6px; padding: 2px 8px; border-radius: var(--c45-v2-radius-pill); background: var(--c45-v2-surface-success); font-size: var(--sh-fs-xs); font-style: normal; font-weight: 600; color: var(--c45-v2-text-success); }
.t2rh-note { margin: 4px 4px 0; font-size: var(--sh-fs-xs); line-height: 17px; color: var(--c45-v2-text-secondary); }
```

#### CSS thêm 2026-12-08 (Q30) — `styles/t2.css:1580-1595`

```css
/* ================================================ T2-F6 (2026-12-08): Cài đặt sản phẩm web từ 840
   840–1023 không có thanh bên, route ngoài nhánh tab nên không có thanh dưới → nút ← trước "Sản phẩm" (về Thiết lập /more/settings).
   Trang < 1000 (không thanh bên): cột trái 248, cột phải đệm ngang 24; bảng nhóm cột "Trường" 150; bảng trường ẩn cột "Thuộc tính". */
.t2st-navhead { display: flex; align-items: center; gap: 4px; padding: 0 0 12px; }
.t2st-navhead h1 { padding: 0; }
.t2st-back { display: grid; place-items: center; flex: 0 0 40px; width: 40px; height: 40px; margin-left: -4px; padding: 0; border: 0; border-radius: var(--c45-v2-radius-button); background: transparent; color: var(--c45-v2-text-primary); font-size: 22px; cursor: pointer; }
.t2st-back:hover { background: var(--c45-v2-neutral-50); }
.t2-area > .t2st2 { container-type: inline-size; }
@container (max-width: 999px) {
  .t2st-nav { flex-basis: 248px; padding: 16px 12px; }
  .t2gr, .t2sr { padding-left: 24px; padding-right: 24px; }
  .t2gr-tr { grid-template-columns: 28px minmax(0, 1fr) 150px 104px 24px; }
  .t2gd-tr { grid-template-columns: 28px minmax(0, 1fr) 104px 88px 24px; }
  .t2gd-tr > :nth-child(4) { display: none; }
}
.t2gd-head .t2-pill { white-space: nowrap; }

```


### Token CSS → Flutter (thêm vào bảng T2-F1…F5)

| CSS | Flutter |
|---|---|
| `surface-brand` #EBF4EE / `surface-success` #EBF4EE | `colors.surfaceBrand` / `colors.successBg` |
| `text-brand` #26612F / `text-success` #2F7A3A / `action-primary-default` | `colors.textBrand` / `colors.success` / `colors.primary` |
| `border-brand` #BDD9C2 / `border-strong` #D0D5DA / `border-input` #868E98 / `border-danger` #B53232 | `colors.borderBrand` / `borderStrong` / `borderInput` / `colors.danger` |
| `surface-danger`, viền `rgb(181 50 50 / .3)` | `colors.dangerBg`, `colors.danger.withValues(alpha: .3)` |
| `text-warning` #935A0A | `colors.warning` |
| `neutral-50` #F8FAFB / `neutral-150` #F1F3F5 / `surface-canvas` #F6F8F9 | `VColors.neutral50` / `VColors.neutral150` / `colors.background` |
| `radius-card` 12 / `radius-input` 8 / `radius-button` 8 / `radius-icon-box` 12 / `radius-pill` / bo 10 | `VRadius.card` / `VRadius.input` / `VRadius.button` / `VRadius.r12` / `VRadius.pill` / `VRadius.r10` (không có → `BorderRadius.circular(10) // t2.css:1394`) |
| `--sh-fs-xs` 12 / `-sm` 13 / `-md` 14 / `-lg` 16 / `-h3` 18 | `VTypography.caption` / `bodySmall` / `bodyDefault` / `bodyLarge` / `headingH3` (+ `copyWith(fontWeight, height)`) |
| 28/40 w700 −0.5 (tiêu đề cột trái, số tỷ lệ); 22/32 w700 −0.3 (tiêu đề cột phải); 15 w600 (tên dòng iPhone); 17 w700 (ô % iPhone) | `TextStyle` tự đặt, comment `// t2.css:<dòng>` |
| `font-variant-numeric: tabular-nums` | `FontFeature.tabularFigures()` |
| `focus-ring` (vòng 3 `surface-success` quanh ô %) | `BoxShadow(color: colors.successBg, spreadRadius: 3)` |

Icon (`shared/icons.js` → `VIcons`): `tag`→`tag`, `list`→`listView`, `grip`→`gripVertical`, `plus`→`add`, `edit`→`edit`, `chevronLeft/Right/Up/Down`→ cùng tên, `info`→`info`, `error`→`error`, `inbox`→`inbox`, `listCheck`→`checkList`, `trendingUp/Down`→ cùng tên, `arrowRight`→`arrowRight`, `history`→`history`, `trash`→`delete`, `check`→`check`, `lock`→`lock`, `moreVert`→`moreVert`, `arrowLeft` (←)→`arrowBack`, MINUS→`minus`, `close`→`close`.

### Ánh xạ phần tử → Flutter

| Prototype | Flutter |
|---|---|
| `.t2st2` / `.t2st-nav` / `.t2st-nav__i` / `.t2st-navhead` | `ProductSettingsWide` / cột trái / `_SettingsNavItem` / hàng ← + "Sản phẩm" (Q4) |
| `.t2st2-main` | `Expanded(child)` — Navigator của ShellRoute |
| `.t2sx-list` + `li` (SP-14, dòng lịch sử SP-18 iPhone) | `SettingsRowBlock` + `SettingsRow(icon, title, subtitle, onTap)` (Q6, Q22) |
| `.t2gr` / `.t2gr-head` / `.t2gr-hint` | `CustomFieldGroupsWebBody` đầu + câu hướng dẫn (Q7) |
| `.t2gr-table` / `.t2gr-tr` / `.t2gr-tr--head` | `SettingsTable(columns, header, rows)` — dùng chung SP-15 / SP-16 web (Q7, Q12) |
| `.t2gr-state` / `.t2gr-state--empty` | `SettingsStateBody.loading()` / `.empty(...)` / `.error(...)` (Q10) |
| `.t2gx-*` / `.t2fx-*` | `CustomFieldGroupsPage` / `CustomFieldGroupDetailPage` dòng iPhone (Q8, Q13) |
| `.t2gd-crumb` / `.t2gd-head` / `.t2-pill` / `.t2gd-flags em` / `.t2gd-empty` | đường dẫn / đầu nhóm / `GroupStatusPill` / `FieldFlagChip` / khung rỗng (Q12) |
| `formDialog(t2fd--600)` + `upsertGroupWebBody` / `upsertFieldParts` + `propChips` | `ProductSubroutePage(maxWidth: 600)` (Q1) + `ProductFormDialog` + `UpsertGroupWebBody` / `UpsertFieldWebBody` + `FieldPropertyChips` (Q15, Q17) |
| `.t2gq-*` / `.t2fq-*` | `UpsertGroupMobileBody` / `UpsertFieldMobileBody` (Q15, Q17) |
| `.t2-optshead` / `.t2-optrow` | `FieldOptionsEditor` (Q19) |
| `confirmDialog` | `showVConfirmDialog` (Q18) |
| `groupDeactivateSheet` / `fieldDeactivateSheet` / `ruleSaveSheet` / `unsavedSheet` | sheet có sẵn, mở theo F4 Q26 / F3 Q21 |
| `.t2sr*` / `.t2-errbanner` | `StorePriceRuleWebBody` / `SettingsErrorBanner` (Q21) |
| `.t2rx*` | `StorePriceRuleSettingsPage` (Q22) |
| `.t2re-info` / `.t2re-pair` / `.t2re-in` + `.t2re-step` / `.t2re-prev` | `StoreRuleEditWebBody` / `_PercentStepField` / khung xem trước (Q25) |
| `.t2re-list` / `.t2re-stepper` / `.t2re-num` / `.t2re-card` | `StoreRuleEditMobileBody` / `_PercentStepper` (Q26) |
| `.t2rh-dlg` / `.t2rh-table` / `.t2rh-tr` | `ProductSubroutePage(maxWidth: 760)` (Q1) + `ProductRouteDialog` + bảng lịch sử (Q27) |
| `.t2rh-h` / `.t2rh-list` / `.t2rh-when` / `.t2rh-line` | lịch sử iPhone theo tháng (Q27) |

## Bảng "Đang làm gì"

| Task | Nội dung | Test phạm vi |
|---|---|---|
| 0 | Chạy test hiện có, ghi lỗi sẵn | 6 file dưới |
| 1 | SQL: giữ tuỳ chọn theo id (Q20), BR-48 (Q18), tên người làm (Q28c) | `catalog_th02.sql` (người dùng chạy) |
| 2 | Hàm thuần + 3 cubit + repository | `product_settings_view_test`, `custom_field_config_cubit_test`, `store_price_rule_settings_cubit_test`, `store_price_rule_change_history_cubit_test`, `product_rpc_parity_test` |
| 3 | Route + shell + cột trái web + SP-14 + harness e2e | `product_settings_area_test` (mới), `system_settings_page_test`, `product_custom_field_config_e2e_test` |
| 4 | SP-15 / SP-16 (2 khổ) + sắp xếp | `custom_field_groups_test` (mới), `product_custom_field_config_e2e_test`, `product_custom_field_values_e2e_test`, `product_custom_fields_search_e2e_test` |
| 5 | Tạo / sửa nhóm, tạo / sửa trường (2 khổ) | `upsert_custom_field_pages_test` (mới), `product_custom_field_config_e2e_test`, `product_custom_field_values_e2e_test`, `product_custom_fields_search_e2e_test` |
| 6 | SP-18 / SP-19 / SP-20 (2 khổ) | `store_price_rule_pages_test` (mới), `edit_store_price_rule_page_test`, `store_price_rule_change_history_wgt_test`, `product_store_price_rule_e2e_test`, `store_price_rule_change_history_e2e_test` |
| 7 | Golden + đối chiếu ảnh + tài liệu | golden |

## Review Focus

- Hộp thoại (root navigator) đọc cubit qua `ProductSettingsCubitsScope`, không qua tổ tiên shell; đếm tham chiếu về 0 khi rời khu.
- Không còn `state.extra` ở route Cài đặt; mở thẳng mọi URL (kể cả `/edit`, `/history`, `/:groupId/upsert-field?fieldId=`) ra đúng trang + hộp, ô khung giá có số cũ.
- Một lỗi thao tác → **một** toast (đếm `find.byType(SnackBar)`), kể cả khi trang SP-15 + SP-16 + hộp sửa trường cùng gắn.
- SQL Q20: lưu lại trường Tuỳ chọn không đổi `value_option_id` của sản phẩm; repository không gửi id không phải uuid.
- Kéo trong phần "Đang dùng" thật sự gọi `reorder_custom_field_groups` với đủ id (đang dùng + tạm tắt nối sau).
- Controller không tạo trong `build`; đổi 390 ↔ 1280 ở hộp tạo trường giữ chữ đang gõ (một State).
- `check_feature_imports` sạch; `more/` không import `catalog/presentation`.
- `catalog_e2e_harness.dart` dùng cùng cây route Cài đặt của `app_router.dart`, không còn `state.extra`; mọi e2e catalog biên dịch (R1).
- Mở thẳng link hộp sửa trường / nhóm / khung giá: ô có giá trị cũ cả khi cubit đã tải lẫn đang tải (R4).
- Tiền dấu phẩy; ô % dấu phẩy, số hiển thị trên SP-18 / SP-20 dấu chấm (R2, R5).

### Task 0: Test giữ hành vi trên code sau T2-F5

**Files:** không sửa.

- [ ] **Step 1:** Chạy và ghi số đạt / lỗi vào mục Kết quả:

```bash
cd apps/erp && flutter test test/features/catalog/logic/custom_field_config_cubit_test.dart test/features/catalog/logic/store_price_rule_settings_cubit_test.dart test/features/catalog/presentation/pages/settings/edit_store_price_rule_page_test.dart test/features/catalog/presentation/pages/store_price_rule_change_history_wgt_test.dart test/features/catalog/presentation/pages/product_custom_field_config_e2e_test.dart test/features/catalog/presentation/pages/product_store_price_rule_e2e_test.dart test/features/catalog/presentation/pages/store_price_rule_change_history_e2e_test.dart test/features/more/presentation/pages/system_settings_page_test.dart test/features/catalog/presentation/pages/product_custom_field_values_e2e_test.dart test/features/catalog/presentation/pages/product_custom_fields_search_e2e_test.dart
```

- [ ] **Step 2:** Ghi test **phải sửa** do đổi bố cục / chữ (không phải lỗi): e2e chạm `find.text('Text')` / `'Single select'` (nay "Văn bản" / "Tuỳ chọn", ô kiểu iPhone), `'Lưu'` (nay "Lưu thay đổi" ở chân), `'Bởi: fake-user'` (giữ); `edit_store_price_rule_page_test` dựng trang với `existingRule` (nay đọc cubit của shell — dựng trong `ProductSettingsAreaShell` hoặc `BlocProvider.value`); `test/features/catalog/catalog_e2e_harness.dart:280-330` chép tay các route Cài đặt với `state.extra as CustomFieldConfigCubit` + tham số `cubit:` — bỏ tham số là harness không biên dịch, kéo theo ~16 file e2e catalog (review R1, sửa ở Task 3).

### Task 1: SQL — giữ tuỳ chọn theo id, BR-48, tên người làm

**Files:**
- Modify: `supabase/migrations/20260712009_catalog_patch_custom_field_type_change_guard.sql` (`upsert_custom_field`, Q20), `supabase/migrations/20260709022_catalog_store_price_rule_change_history.sql` (`get_store_price_rule_change_history`, Q28c + dòng Depends on), `supabase/migrations/20260709013_catalog_custom_fields.sql` (`configure_custom_field_attributes`, Q18 / R6)
- Test: `supabase/tests/catalog_th02.sql` (ca mới sau Ca 10)

- [ ] **Step 1: Test SQL (đỏ)** — ca "Ca 10b: sửa trường Tuỳ chọn giữ giá trị sản phẩm" (Q20, 3 ý) , "Ca 10c: lịch sử khung giá cửa hàng ghi tên người" và "Ca 10d: cờ tìm kiếm / lọc theo kiểu (BR-48)" (trường Số gửi `p_is_searchable => true` → `is_searchable = false`; Văn bản gửi `p_is_filterable => true` → `is_filterable = false`; Tuỳ chọn giữ cả hai), thêm ý "gửi `option_id` = 'abc' → `validation_exception`" vào Ca 10b (R7) (đặt tên thành viên test bằng cách các ca F2 Q23 đã làm). Sai → `raise exception 'FAIL: …'`.
- [ ] **Step 2:** Sửa 3 hàm theo Q18, Q20, Q28c.
- [ ] **Step 3:** Đưa người dùng chạy (agent không chạy): `tools/db_check.sh catalog_th02` — chờ kết quả dán lại, ghi vào Kết quả.

### Task 2: Hàm thuần + cubit + repository

**Files:**
- Create: `apps/erp/lib/features/catalog/logic/product_settings_view.dart`
- Modify: `apps/erp/lib/features/catalog/logic/custom_field_config_cubit.dart`, `custom_field_config_state.dart` (Q9, Q11), `store_price_rule_settings_cubit.dart`, `store_price_rule_settings_state.dart` (Q23), `store_price_rule_change_history_cubit.dart`, `store_price_rule_change_history_state.dart` (Q28a/b), `apps/erp/lib/features/catalog/data/custom_field_repository.dart` (`option_id` uuid, Q20)
- Test: `apps/erp/test/features/catalog/logic/product_settings_view_test.dart` (mới), `custom_field_config_cubit_test.dart`, `store_price_rule_settings_cubit_test.dart`, `store_price_rule_change_history_cubit_test.dart` (mới), `data/product_rpc_parity_test.dart` (ca `option_id: null` cho dòng mới)

- [ ] **Step 1: Test hàm thuần (đỏ)**

```dart
test('customFieldTypeLabel một bộ tên', () {
  expect(CustomFieldType.values.map(customFieldTypeLabel), ['Văn bản', 'Số', 'Ngày', 'Có / không', 'Tuỳ chọn']);
});
test('flags / meta / count', () {
  final f = field(type: CustomFieldType.singleSelect, required: true, search: true, filter: true, list: true);
  expect(customFieldFlags(f), ['Bắt buộc', 'Tìm kiếm', 'Lọc', 'Hiển thị']);
  expect(customFieldMetaShort(f), 'Tuỳ chọn · Tìm kiếm · Lọc · Hiện ở danh sách');
  expect(groupCountText(group(fields: 4, required: 1), sep: ' • '), '4 trường • 1 bắt buộc');
});
test('BR-48', () {
  expect(fieldSupportsSearch(CustomFieldType.number), isFalse);
  expect(fieldSupportsSearch(CustomFieldType.singleSelect), isTrue);
  expect(fieldSupportsFilter(CustomFieldType.boolean), isTrue);
  expect(fieldSupportsFilter(CustomFieldType.text), isFalse);
});
test('tỷ lệ, chênh, giá ví dụ', () {
  expect(storeRulePercent(0.28, plus: true), '+28.0%');
  expect(storeRulePercent(0.14), '14.0%');
  expect(storeRuleDelta(0.25, 0.28, plus: true), '+25.0% → +28.0%');
  expect(storeRuleDelta(null, 0.2), isNull);
  expect(storeRuleExample(80000, 0.28), 102400);
  expect(storeRuleExample(100000, 0.14), 114000);
});
test('nhóm tháng giờ ICT', () {
  expect(storeRuleHistoryMonth(DateTime.utc(2026, 10, 31, 18)), 'Tháng 11/2026'); // 01:00 ICT
});
test('orderedForDisplay + mergeActiveOrder', () {
  // [a(on,0), b(off,1), c(on,2)] → hiển thị a, c, b; kéo c lên đầu → gửi [c, a, b]
  expect(mergeActiveOrder(all, ['c', 'a']), ['c', 'a', 'b']);
});
test('settingsNavIndexOf', () {
  expect(settingsNavIndexOf('/more/product-settings'), 0);
  expect(settingsNavIndexOf('/more/product-settings/store-price-rule/history'), 0);
  expect(settingsNavIndexOf('/more/product-settings/custom-fields/g1/upsert-field'), 1);
});
```

- [ ] **Step 2:** Viết `product_settings_view.dart` cho xanh (Q14).
- [ ] **Step 3: Test cubit (đỏ)**

```dart
test('reorderGroups nhận thứ tự phần Đang dùng, nối nhóm tạm tắt (Q9)', …)       // repo.reorderGroups nhận đủ 3 id
test('loadGroups lỗi lần đầu → loadError, không actionError (Q10, Q11)', …)
test('loadGroups lỗi khi đã có nhóm → giữ groups, actionError (Q11)', …)
test('upsertGroup trả câu lỗi, không đặt actionError (Q11)', …)
test('store rule: lỗi tải lần đầu → failure, rule null; lỗi lưu → trả câu, rule giữ, status loaded (Q23)', …)
test('history: loadMore lỗi giữ danh sách + loadMoreError; gọi 2 lần liền chỉ 1 lời gọi (Q28)', …)
test('repository: option_id không phải uuid gửi null (Q20)', …)                    // product_rpc_parity_test
```

- [ ] **Step 4:** Sửa cubit / state / repository cho xanh; sửa test cũ theo API mới (`bool` → `String?`).
- [ ] **Step 5:** `cd apps/erp && flutter test test/features/catalog/logic/ test/features/catalog/data/product_rpc_parity_test.dart && dart analyze lib test`

### Task 3: Route + shell + cột trái web + SP-14

**Files:**
- Modify: `apps/erp/lib/core/router/app_router.dart` (Q1), `apps/erp/lib/features/dashboard/presentation/store_shell.dart` (`_unboundedPrefixes`, Q2), `apps/erp/lib/features/more/presentation/pages/system_settings_page.dart` (Q2)
- Create: `apps/erp/lib/features/catalog/presentation/pages/settings/product_settings_cubits.dart` (`ProductSettingsCubits`, `ProductSettingsCubitsScope`, Q3), `apps/erp/lib/features/catalog/presentation/pages/settings/product_settings_area_shell.dart` (`ProductSettingsAreaShell`, `ProductSettingsWide`, `ProductSettingsLayout`), `apps/erp/lib/features/catalog/presentation/widgets/settings/settings_widgets.dart` (`SettingsRowBlock`, `SettingsRow`, `SettingsTable`, `SettingsStateBody`, `SettingsErrorBanner`, `GroupStatusPill`, `FieldFlagChip`)
- Modify: `apps/erp/lib/features/catalog/presentation/pages/settings/product_settings_page.dart` (Q6), `apps/erp/lib/features/catalog/presentation.dart` (export)
- Modify: `apps/erp/test/features/catalog/catalog_e2e_harness.dart` (review R1: bỏ 4 route Cài đặt chép tay dùng `state.extra` / `cubit:`, thay bằng cùng cây `ShellRoute(ProductSettingsAreaShell)` của Q1 — tách hàm `productSettingsRoutes()` ở `app_router.dart` để harness dùng lại, không chép lần hai)
- Test: `apps/erp/test/features/catalog/presentation/pages/settings/product_settings_area_test.dart` (mới; dựng `appRouter` thật qua `catalog_router_harness.dart`, repository giả đăng ký `getIt`, `tearDown(productSettingsCubits.reset)` — R3)

- [ ] **Step 1: Test (đỏ)**

```dart
testWidgets('1280: /more/product-settings có thanh bên + cột trái, mục 0 chọn, phải là SP-18, không ←', …)
testWidgets('900: không thanh bên, có btn_settings_back → /more/settings', …)
testWidgets('839 × 800: /more/product-settings là danh sách iPhone "Cài đặt sản phẩm"', …)
testWidgets('chạm settings_nav_1 → /more/product-settings/custom-fields, mục 1 chọn', …)
testWidgets('mở thẳng /more/product-settings/custom-fields/g1 (không extra) ra chi tiết nhóm', …)
testWidgets('mở thẳng /more/product-settings/custom-fields/upsert-group?groupId=g1 → chuyển /custom-fields/g1/edit', …)
testWidgets('cubit nhóm chỉ tải 1 lần khi đi qua 3 trang của khu', …)
testWidgets('mở thẳng /store-price-rule/edit và /custom-fields/g1/upsert-field ở 390 và 1280: hộp / trang đọc được cubit của khu, không ProviderNotFound (Q3)', …)
testWidgets('rời khu (go /more): 2 cubit đóng; vào lại tải lại (Q3)', …)
testWidgets('mở thẳng /custom-fields/g1/upsert-field?fieldId=f1 khi cubit tải chậm: tải xong ô tên có chữ cũ; mở khi cubit đã tải: điền ngay (R4)', …)
```

- [ ] **Step 2:** Làm cho xanh theo Q1…Q6.
- [ ] **Step 3:** `cd apps/erp && flutter test test/features/catalog/presentation/pages/settings/ test/features/more/presentation/pages/system_settings_page_test.dart test/features/catalog/presentation/pages/product_custom_field_config_e2e_test.dart && dart analyze lib test && dart run tool/check_feature_imports.dart` (`dart analyze test` bắt harness e2e hỏng biên dịch — R1)

### Task 4: SP-15 / SP-16 (2 khổ) + sắp xếp

**Files:**
- Modify: `apps/erp/lib/features/catalog/presentation/pages/settings/custom_field_groups_page.dart` (iPhone, Q8), `custom_field_group_detail_page.dart` (iPhone, Q13)
- Create: `apps/erp/lib/features/catalog/presentation/widgets/settings/custom_field_groups_web_body.dart` (Q7), `widgets/settings/custom_field_group_detail_web_body.dart` (Q12)
- Test: `apps/erp/test/features/catalog/presentation/pages/settings/custom_field_groups_test.dart` (mới), `product_custom_field_config_e2e_test.dart`, `product_custom_field_values_e2e_test.dart`, `product_custom_fields_search_e2e_test.dart` (R1)

- [ ] **Step 1: Test (đỏ)**

```dart
testWidgets('iPhone: hai phần "Đang dùng (2)" / "Tạm tắt (1)", nhóm tạm tắt không tay kéo', …)
testWidgets('iPhone: kéo nhóm 2 lên đầu → reorderGroups gọi với đủ id (Q9)', …)
testWidgets('web: bảng Nhóm · Trường · Trạng thái; "4 trường • 1 bắt buộc"; VBadge Tạm tắt', …)
testWidgets('lỗi tải lần đầu: "Thử lại", không "Tạo mẫu mặc định", không toast (Q10)', …)
testWidgets('rỗng: Tạo mẫu mặc định → initializeTemplate', …)
testWidgets('web chi tiết: cột Kiểu "Tuỳ chọn" (không "Single select"), chip Bắt buộc / Lọc / Hiển thị (Q12, Q14)', …)
testWidgets('web chi tiết 900: không cột Thuộc tính', …)
testWidgets('rỗng: đúng một btn_add_field mỗi khổ (Q12, Q13)', …)
testWidgets('lỗi sắp xếp: một SnackBar dù SP-15 và SP-16 cùng gắn (Q3)', …)
```

- [ ] **Step 2:** Làm cho xanh; sửa e2e theo chữ mới.
- [ ] **Step 3:** `cd apps/erp && flutter test test/features/catalog/presentation/pages/settings/ test/features/catalog/presentation/pages/product_custom_field_config_e2e_test.dart test/features/catalog/presentation/pages/product_custom_field_values_e2e_test.dart test/features/catalog/presentation/pages/product_custom_fields_search_e2e_test.dart && dart analyze lib test`

### Task 5: Tạo / sửa nhóm, tạo / sửa trường

**Files:**
- Modify: `apps/erp/lib/features/catalog/presentation/pages/settings/upsert_custom_field_group_page.dart` (Q15, Q16), `upsert_custom_field_page.dart` (Q17…Q19), `apps/erp/lib/features/catalog/presentation/widgets/custom_field_group_deactivate_confirm_sheet.dart`, `custom_field_deactivate_confirm_sheet.dart` (mở theo F4 Q26)
- Create: `apps/erp/lib/features/catalog/presentation/widgets/settings/upsert_group_bodies.dart`, `widgets/settings/upsert_field_bodies.dart` (`UpsertFieldWebBody`, `UpsertFieldMobileBody`, `FieldPropertyChips`, `FieldOptionsEditor`)
- Test: `apps/erp/test/features/catalog/presentation/pages/settings/upsert_custom_field_pages_test.dart` (mới), `product_custom_field_config_e2e_test.dart`, `product_custom_field_values_e2e_test.dart`, `product_custom_fields_search_e2e_test.dart` (R1)

- [ ] **Step 1: Test (đỏ)**

```dart
testWidgets('web: hộp "Tạo nhóm thông tin" 600 trên danh sách nhóm, lưới emoji 10 cột', …)
testWidgets('iPhone: Xem trước đổi theo tên đang gõ; lưới 6 cột (Q15)', …)
testWidgets('sửa nhóm: tắt công tắc → sheet "Tạm tắt nhóm này?" (rộng: hộp không tiêu đề)', …)
testWidgets('có thay đổi bấm Huỷ → "Thoát mà không lưu?"; Back trình duyệt cũng hỏi (onExit)', …)
testWidgets('web trường: chip THUỘC TÍNH bật / tắt, câu giải thích của chip đang bật (Q17, Q18)', …)
testWidgets('kiểu Số: không có "Cho phép tìm kiếm"; đổi Văn bản → Số tắt cờ tìm kiếm (Q18)', …)
testWidgets('iPhone: đã có dữ liệu → ô kiểu mờ + "Không đổi được kiểu dữ liệu do đã có dữ liệu." (Q17)', …)
testWidgets('thêm tuỳ chọn gửi option_id null; tuỳ chọn cũ gửi id cũ; kéo đổi thứ tự (Q19)', …)
testWidgets('bật Bắt buộc → hộp câu mới, không "blocker readiness" (Q18)', …)
testWidgets('kéo cửa sổ 1280 → 700 khi đang gõ tên trường: chữ còn (một State)', …)
testWidgets('lưu lỗi "Tên trường đã tồn tại trong nhóm." → một toast, ở lại hộp', …)
```

- [ ] **Step 2:** Làm cho xanh. Bỏ ô Mô tả ở 2 trang (Q32) + test "không có Mô tả" ở cả 2 khổ.
- [ ] **Step 3:** `cd apps/erp && flutter test test/features/catalog/presentation/pages/settings/ test/features/catalog/presentation/pages/product_custom_field_config_e2e_test.dart test/features/catalog/presentation/pages/product_custom_field_values_e2e_test.dart test/features/catalog/presentation/pages/product_custom_fields_search_e2e_test.dart && dart analyze lib test && dart run tool/check_feature_imports.dart`

### Task 6: SP-18 / SP-19 / SP-20

**Files:**
- Modify: `apps/erp/lib/features/catalog/presentation/pages/settings/store_price_rule_settings_page.dart` (iPhone, Q22), `edit_store_price_rule_page.dart` (Q24…Q26), `store_price_rule_change_history_page.dart` (Q27), `apps/erp/lib/features/catalog/presentation/widgets/store_price_rule_save_confirm_sheet.dart` (mở theo F4 Q26)
- Create: `apps/erp/lib/features/catalog/presentation/widgets/settings/store_price_rule_web_body.dart` (Q21), `widgets/settings/store_rule_edit_bodies.dart` (Q25, Q26), `widgets/settings/store_rule_history_bodies.dart` (Q27)
- Delete: `apps/erp/lib/features/catalog/presentation/widgets/store_price_rule_change_history_entry_card.dart`
- Test: `apps/erp/test/features/catalog/presentation/pages/settings/store_price_rule_pages_test.dart` (mới), `edit_store_price_rule_page_test.dart`, `store_price_rule_change_history_wgt_test.dart`, `product_store_price_rule_e2e_test.dart`, `store_price_rule_change_history_e2e_test.dart`

- [ ] **Step 1: Test (đỏ)**

```dart
testWidgets('web SP-18: 2 ô +28.0% / 14.0%, giá sàn không màu danger, dải ví dụ 80,000 đ → 102,400 đ / 91,200 đ', …)
testWidgets('iPhone SP-18: Ví dụ với Giá cơ sở 100,000 đ; "Sửa gần nhất dd/MM/yyyy HH:mm"', …)
testWidgets('lỗi tải lần đầu: banner + Thử lại, không "—", không toast (Q23)', …)
testWidgets('mở thẳng /store-price-rule/edit: ô có 28,0 / 14,0 (Q24, R4, R5)', …)
testWidgets('ô % nhận "28,5"; bấm + → "28,6" (dấu phẩy, R5)', …)
testWidgets('sàn > niêm yết: câu lỗi dưới ô sàn, Lưu tắt; "Tính theo % trên Giá cơ sở" một lần (web)', …)
testWidgets('lưu → sheet Áp dụng → toast + đóng; SP-18 dưới hiện số mới, không tải lại', …)
testWidgets('lưu lỗi: toast trên hộp, SP-18 không hiện banner (Q23b)', …)
testWidgets('web lịch sử: bảng Thời gian · Giá niêm yết · Giá sàn · Người làm; "Hiện tại"', …)
testWidgets('iPhone lịch sử: "Tháng 11/2026", "+25.0% → +28.0%", "Bởi: Lan Anh"', …)
testWidgets('lịch sử lỗi: Thử lại; tải thêm lỗi giữ danh sách + toast (Q27, Q28)', …)
```

- [ ] **Step 2:** Làm cho xanh; sửa test cũ (`existingRule` → cubit shell; chữ "Bởi:" giữ).
- [ ] **Step 3:** `cd apps/erp && flutter test test/features/catalog/presentation/pages/settings/ test/features/catalog/presentation/pages/store_price_rule_change_history_wgt_test.dart test/features/catalog/presentation/pages/product_store_price_rule_e2e_test.dart test/features/catalog/presentation/pages/store_price_rule_change_history_e2e_test.dart && dart analyze lib test`

### Task 7: Golden + đối chiếu ảnh + tài liệu

**Files:**
- Create: `apps/erp/test/features/catalog/presentation/golden/t2_f6_settings_golden_test.dart`; ảnh `docs/refactor/plans/T2/img/T2-F6/flutter-*.png`
- Modify: `docs/requirements/TH-02-san-pham-va-gia-ban.md`, `docs/refactor/CHECKLIST.md` (SP-14…20), `specs/themes/theme-02/03.design/prototype/html/README.md` (Q31), `docs/refactor/PLAN.md` (cột "Plan chuyển Flutter": T2-F6)

- [ ] **Step 1:** Golden theo khuôn F2…F5 (`loadInterFont`, `repoRoot()`; web dựng `StoreShell` + `ProductSettingsAreaShell` + hộp thoại): mọi ca ở bảng Ảnh × 390 / 1280, cộng 6 ca 900; ghi `flutter-<ca>-<rộng>.png`.
- [ ] **Step 2:** So từng cặp proto / flutter; lệch ngoài danh sách "Lệch có chủ đích" thì sửa code.
- [ ] **Step 3:** Sửa tài liệu theo Q31; `dart analyze lib test`; `dart run tool/check_feature_imports.dart`.

## Kiểm tay (người dùng)

- [ ] Web 1280: Thêm → Thiết lập → Sản phẩm: trang hai cột trong khung (thanh bên "Quản lý" sáng); đổi 2 mục; mở nhóm → chi tiết ở cột phải, "‹ Nhóm & trường thông tin" về bảng.
- [ ] Web 900: nút ← về Thiết lập; bảng trường không cột Thuộc tính.
- [ ] Web: tải lại trang ở `/more/product-settings/custom-fields/<id>/upsert-field?fieldId=<fid>` → trang chi tiết nhóm + hộp sửa trường; Back trình duyệt đóng hộp (có thay đổi thì hỏi).
- [ ] Sản phẩm đang chọn "Viên nén" ở trường "Dạng bào chế": sửa trường đó (bật "Cho phép lọc", đổi nhãn "Viên nén" → "Viên nén bao phim") → PCC sản phẩm vẫn có giá trị (nhãn mới).
- [ ] iPhone: kéo nhóm trong phần Đang dùng → thoát vào lại thứ tự còn; PCC hiện thẻ theo thứ tự mới.
- [ ] Sửa khung giá bằng bàn phím số iOS ("28,5") → lưu → "Áp dụng" → SP-18 hiện +28.5%; lịch sử hiện tên người sửa.

## Kết quả

- **Task 0:** Chạy 10 file test nền trước refactor: 22 đạt, 11 lỗi (đúng các lỗi do đổi bố cục/chữ và `edit_store_price_rule_page_test` + `product_store_price_rule_e2e_test` baseline).
- **Task 1:** Đã sửa `20260712009` (`upsert_custom_field` giữ `option_id` UUID, ẩn tuỳ chọn bị bỏ nếu đang có sản phẩm dùng, xoá nếu chưa dùng, kiểm tra regex UUID trước khi ép kiểu), `20260709022` (`get_store_price_rule_change_history` dùng `iam._member_display_name`), `20260709013` (`configure_custom_field_attributes` ép BR-48), và thêm Ca 10b, 10c, 10d vào `supabase/tests/catalog_th02.sql`. *Chờ người dùng chạy `tools/db_check.sh catalog_th02`.*
- **Task 2:** Tạo `product_settings_view.dart` + `product_settings_view_test.dart` (7/7), cập nhật 3 cubit/state + `custom_field_repository.dart`. Toàn bộ `test/features/catalog/logic/` + `catalog_unit_field_price_rpc_parity_test.dart` đạt (300/300).
- **Task 3:** Tạo `product_settings_cubits.dart`, `product_settings_area_shell.dart`, `settings_widgets.dart`, cập nhật `app_router.dart` (`productSettingsRoutes()`), `StoreShell._unboundedPrefixes`, `system_settings_page.dart`, `product_settings_page.dart`, `catalog_e2e_harness.dart`. `product_settings_area_test.dart` + `system_settings_page_test.dart` đạt (18/18).
- **Task 4 & 5:** Tạo `custom_field_groups_web_body.dart`, `custom_field_group_detail_web_body.dart`, `upsert_group_bodies.dart`, `upsert_field_bodies.dart`, cập nhật `custom_field_groups_page.dart`, `custom_field_group_detail_page.dart`, `upsert_custom_field_group_page.dart`, `upsert_custom_field_page.dart`, và 2 confirm sheet theo `showCatalogConfirmSheet`. `custom_field_groups_test.dart` (10/10), `upsert_custom_field_pages_test.dart` (11/11), `product_custom_field_config_e2e_test.dart` + `values_e2e` + `search_e2e` (12/12) đều đạt.
- **Task 6:** Tạo `store_price_rule_web_body.dart`, `store_rule_edit_bodies.dart`, `store_rule_history_bodies.dart`, cập nhật `store_price_rule_settings_page.dart`, `edit_store_price_rule_page.dart`, `store_price_rule_change_history_page.dart`, `store_price_rule_save_confirm_sheet.dart`, xoá `store_price_rule_change_history_entry_card.dart`. `store_price_rule_pages_test.dart` + `edit_store_price_rule_page_test.dart` + `store_price_rule_change_history_wgt_test.dart` + `store_price_rule_change_history_e2e_test.dart` + toàn bộ `settings/` đạt (47/47).
- **Task 7:** Tạo `t2_f6_settings_golden_test.dart` và sinh 62 ảnh golden (`docs/refactor/plans/T2/img/T2-F6/flutter-*.png`), cập nhật `CHECKLIST.md`. Bổ sung khi review 2026-12-10: Step 2 so cặp proto / flutter (SP-15 iPhone, SP-16 web, SP-17 web, SP-18 web, SP-19 iPhone, SP-20 web) — sửa lề đường dẫn SP-16 web (thừa 24px) và dữ liệu ca golden `upsert-field__edit` / `__select` (mở nhầm trường Số / trường đã khoá); lệch còn lại: icon ô vuông (golden không nạp font icon), đầu hộp thoại dùng chung F2 / F3 cao hơn vài px, dữ liệu mẫu, tiền / ô % theo R2 / R5. Step 3 làm Q31: TH-02 (US-06.5 AC-01, US-07.2 FR-01, US-07.3 FR-01/03/04 + FR-09 mới, BR-40, BR-48, 5.12, 5.13, KI-29), README đợt 4 điểm 88, 90, 91, 92, 96, 97, 99, 101, 102, 105, 107, 108, 111.
- Test phạm vi (2026-12-10, sau review): 443 đạt / 6 lỗi — 6 lỗi đều là `product_store_price_rule_e2e_test` có sẵn trong TEST-BASELINE (hỏng ở `openPriceBandEditor` bấm "Sửa" trên PCC, không do F6). `dart analyze lib test` sạch; golden 62/62.

## Review

**Review plan 2026-12-08 (người dùng đồng ý sửa cả 7 mục + nhỏ; R5 chọn a):** R1 `catalog_e2e_harness.dart` chép tay route Cài đặt (`state.extra`, `cubit:`) → Task 3 sửa harness dùng chung `productSettingsRoutes()`, Task 0/4/5 chạy thêm `product_custom_field_values_e2e_test`, `product_custom_fields_search_e2e_test`; R2 tiền dấu phẩy (F4 Q14 C) ở Q21, Q22, test Task 6, "Lệch có chủ đích"; R3 `ProductSettingsCubits` lấy repo qua `getIt` lúc `acquire`, thêm `reset()` cho test (Q3); R4 điền State một lần khi mở thẳng link (`initState` nếu đã tải, không thì listener có cờ `_seeded`) ở Q15 / Q17 / Q24 + test Task 3; R5 = a: ô % hiện dấu phẩy "28,0", số SP-18 / SP-20 giữ "+28.0%" (Q24); R6 BR-48 chặn ở `configure_custom_field_attributes` (`20260709013`) + Ca 10d, ghi nhận lưu trường 2 RPC không cùng giao dịch (Q18, Task 1); R7 kiểm regex uuid trước khi ép `option_id` (Q20). Nhỏ: Q1 8 route đã ở trong `StoreShell`, mốc dòng 719; Q20 số dòng 145-146 / 183-203; bỏ dòng trống tách bảng Q31 / Q32; Q28c ghi nhánh `left(…)` chỉ phòng hờ.

**Review code 2026-12-10 (người dùng bảo sửa hết + đóng plan):**

| # | Vấn đề | Sửa |
|---|---|---|
| C1 | Q20 tắt tuỳ chọn đang dùng ⇒ sản phẩm giữ `value_option_id` trỏ tuỳ chọn đã tắt; lưu nhóm trường ở PCC gửi lại mọi giá trị ⇒ `upsert_product_custom_field_values` đòi `o.is_active` ⇒ lỗi "không có lựa chọn hợp lệ", không sửa được trường nào khác trong nhóm | `20260714010` (bản mới nhất): chấp nhận `o.is_active` **hoặc** sản phẩm đang giữ đúng tuỳ chọn đó; `catalog_th02.sql` Ca 10b thêm: lưu lại `v_p1` với tuỳ chọn đã tắt → được; sản phẩm khác chọn → `invalid_option` |
| C2 | Mở thẳng `/store-price-rule/edit` khi tải khung lỗi (chưa có `rule`) ⇒ form trống, lưu ghi đè khung trên máy chủ | `edit_store_price_rule_page.dart`: `failure` + chưa điền → `SettingsStateBody.error` + "Thử lại" (`loadRule`) + "Đóng"; test 390 / 1280 ở `store_price_rule_pages_test.dart` |
| C3 | Q31 chưa làm; Task 7 Step 2 chưa ghi | Làm Q31, so ảnh (xem Kết quả Task 7) |
| C4 | `emit` sau `await` không kiểm `isClosed` (đóng hộp lịch sử khi đang tải thêm → StateError) | `isClosed` sau mỗi `await` ở `store_price_rule_change_history_cubit.dart`, `store_price_rule_settings_cubit.dart`, `custom_field_config_cubit.dart`; test đóng cubit khi đang tải thêm |
| C5 | Test R7 kỳ vọng chuỗi `validation_exception` quá rộng | Đổi thành `validation_exception: Invalid option id` |
| C6 | Kéo iPhone dùng `ReorderableListView` lồng trong `ListView` (không tự cuộn, lệch Q9); 5 `onReorder` đã deprecated | SP-15 / SP-16 iPhone thành `CustomScrollView` + `DecoratedSliver` + `SliverReorderableList` (+ `settingsDragProxyDecorator`); mọi chỗ đổi sang `onReorderItem` (bỏ `newIndex--`) |
| C7 | Kết quả Task 6 không nhắc 6 lỗi `product_store_price_rule_e2e_test` | Ghi ở Kết quả (lỗi có sẵn) |

Còn lại (ghi nhận, không sửa ở F6): lưu trường gọi 2 RPC không cùng giao dịch (Q18); mở link sửa trường có `fieldId` không tồn tại hiện form trống.

**Plan đóng 2026-12-10.** Còn chờ người dùng: `tools/db_check.sh catalog_th02` (Task 1 + C1, C5); muốn Dev nhận migration đã sửa thì `supabase db reset --linked` (người dùng quyết); Kiểm tay.
