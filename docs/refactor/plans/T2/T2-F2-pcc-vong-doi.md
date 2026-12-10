# T2-F2 PCC (SP-04) + vòng đời + Checklist (SP-21) + Lịch sử (SP-22) — Implementation Plan

> Phase: 10-8 (Theme 2 về Flutter) · Trạng thái: Plan ✅ (duyệt 2026-12-07, kể cả các mục "mặc định Claude chọn"; bổ sung review 2026-12-08 đã duyệt — Q1, Q2, Q3, Q4, Q5, Q6, Q14, Q17, Q26 sửa; Task 1, 3, 4 thêm file / test) | Làm ✅ 2026-12-08 (còn chạy DB + kiểm tay) | Review ⬜
> **Điều kiện bắt đầu: T2-F1 Làm ✅** (dùng `ProductAreaWide`, `isWideLayout` trong khu, `ProductThumb`, nút × tạm Q16 của F1).
> Tài liệu: PLAN.md mục 10-8 dòng "Theme 2 (TH-02)"; TH-02 US-03.1, US-03.6, EP-08 (US-08.1…08.3, US-08.5; US-08.4 bỏ), mục 5.5 (P-01…P-07); "Rà luồng 2026-12-06".

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking. **Không có bước commit** (AGENTS.md): xong mỗi task liệt kê file đã sửa ở mục Kết quả.

**Goal:** PCC có hai bố cục đúng prototype đã chốt — web: ngăn chi tiết 560 (đầu ngăn, nhóm "Thông tin sản phẩm" / "Giá & tồn kho", Lịch sử, Nâng cao dòng chân); iPhone: thẻ đầu + nhóm dòng (giá trị phải, ›) + "Nâng cao" gập viền đứt. Vòng đời / xoá: web hộp thoại 520 có thẻ sản phẩm, iPhone sheet có thẻ sản phẩm + 2 nút dọc. SP-21 / SP-22: web là **hộp thoại có route riêng** trên khu Sản phẩm (Back trình duyệt chỉ đóng hộp), iPhone toàn màn (danh sách đánh số / dòng thời gian theo ngày). Bỏ khôi phục; sửa kèm nhãn trạng thái, lịch sử ghi tên người, gửi `version`.

**Architecture:** Thêm `rootNavigatorKey` cho `GoRouter`; `/checklist`, `/change-history` thành route con của `/products/items/:productId` nằm ở navigator gốc, dựng bằng **một** lớp `ProductSubroutePage` (route không che kín): rộng → nền mờ + hộp thoại giữa cửa sổ (khu + ngăn vẫn ở sau), hẹp → trang toàn màn. PCC chia `ProductDetailPane` (web, ← `pcc-web.js`) / `ProductControlCenterNarrow` (iPhone, ← `pcc.js`), cùng `ProductControlCenterCubit`; hàm thuần (nhãn, dòng phụ, giá trị dòng) vào `logic/product_control_center_view.dart`. PCC tự tải lại khi URL trở về `/products/items/:id` từ một màn con (một cơ chế, thay `_reloadAfterPush`).

**Tech Stack:** Flutter 3.44.8, flutter_bloc, go_router 17.5.0, `c45_design_system` 1.10.0; Postgres (Supabase) migration.

**Spec:** thiết kế "Theme 2 về Flutter" duyệt trong chat 2026-12-07 (chép ở T2-F1 mục "Thiết kế đã duyệt"). Người dùng chốt 2026-12-07: màn con web là hộp thoại **giữ route**, Back chỉ đóng hộp; khu < 920 ngăn đè. Nguồn hình: `app/pcc.js`, `app/pcc-web.js`, `app/main.js` (`pccArea`), `styles/t2.css` (thư mục `specs/themes/theme-02/03.design/prototype/html/`).

## Global Constraints

- Như T2-F1. Giữ `Key`: `wgt_e01_u02_fr01_01`, `wgt_e02_u03_fr01_01` (PCC, cả 2 khổ), `wgt_e02_u03_checklist` (checklist, cả trang lẫn hộp thoại).
- Chữ (câu sheet, toast, nhãn nút, câu blocker, tiêu đề lịch sử) giữ nguyên trừ điều ghi ở Quyết định.
- Không sửa `c45_design_system`. Không import `presentation/` của feature khác. Màn kho `/warehouse/stock/:id` (Theme 7) mở như cũ.
- Migration: sửa migration gốc (PLAN.md); người dùng tự chạy `tools/db_check.sh`. Chỉ chạy test liệt kê ở từng task.

## Quyết định

| # | Quyết định | Lý do |
|---|---|---|
| Q1 | **`rootNavigatorKey`**: `lib/core/router/root_navigator_key.dart` `final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');` → `GoRouter(navigatorKey: rootNavigatorKey, …)`. Test dựng `appRouter` thật (`catalog_router_harness.dart`) tự có. **GoRouter riêng trong `catalog_e2e_harness.dart` vẫn khai báo `/products/items/:productId/checklist` và `/change-history` top-level** (dòng 138, 204, 271, 374, 392; 7 test dùng, gồm `product_readiness_e2e_test`, `product_change_history_e2e_test`) — giữ nguyên các route đó (không cần khoá), nên trang checklist / lịch sử phải chạy được **ngoài** `ProductSubroutePage`: đọc `ProductSubrouteScope.maybeOf(context)`, không có scope → toàn màn (Q2) | Route con lên navigator gốc phải có khoá (`parentNavigatorKey`); review 2026-12-08 |
| Q2 | **`ProductSubroutePage<T>`** (`catalog/presentation/routing/product_subroute_page.dart`): `Page<T>` tạo `_ProductSubrouteRoute` (`PageRoute`, `opaque: false`, `barrierDismissible: false`, `maintainState: true`). `buildPage` → `LayoutBuilder`: `isWideLayout(context)` → `Stack[ GestureDetector(onTap: pop, ColoredBox(neutral900 α .48)), Center(ConstrainedBox(maxWidth, ProductSubrouteScope(isDialog: true, maxWidth, child))) ]`; hẹp → `ColoredBox(colors.background, ProductSubrouteScope(isDialog: false, child))`. **Route không dựng `ProductRouteDialog`** (route không biết tiêu đề) — trang con tự dựng `ProductRouteDialog` khi `isDialog`, `VPageScaffold` khi không (review 2026-12-08: bản trước để cả route lẫn trang bọc → bọc 2 lần). `ProductSubrouteScope.maybeOf(context)` null (route top-level của `catalog_e2e_harness`, Q1) ⇒ coi như `isDialog: false`. `buildTransitions`: rộng fade 150 ms; hẹp trượt phải → trái như `MaterialPageRoute`. **Một lớp cho cả 2 khổ** (`Page.canUpdate` so `runtimeType` — đổi lớp theo bề ngang sẽ thay route và mất State khi kéo cửa sổ). Hẹp dùng `Theme.of(context).pageTransitionsTheme.buildTransitions(this, …)` để giữ vuốt quay lại iOS như `MaterialPage` hiện tại. Esc → `Navigator.maybePop` (`Shortcuts` + `DismissIntent`) | Người dùng chốt 2026-12-07 (hộp thoại giữ route); prototype vẽ hộp trên khu (`main.js` nhánh `checklist` / `history` ≥ 840) |
| Q3 | `ProductRouteDialog({required String title, String? subtitle, required Widget body, Key? key})` (← `.t2-dialog` + `.t2cl-head`) — **không nhận `maxWidth`**, bề ngang do route đặt (Q2, `ProductSubrouteScope.maxWidth`): nền `surface`, bo `VRadius.r16` (`radius-sheet`), bóng `VShadows.e4`, lề ngang tối thiểu 16 với mép cửa sổ (840 → hộp lịch sử rộng 808), cao tối đa 85 % cửa sổ, `ClipRRect`; đầu đệm 20/24/16, gạch dưới, tiêu đề `headingH3` w700 h 26, phụ `bodySmall` w500 `textSecondary` cách 2, nút × 40 bo `VRadius.button` (`semanticLabel: 'Đóng'`) → `context.pop()`. Hẹp: dùng chung `body` trong `VPageScaffold(title, subtitle, leading ←)` do từng màn tự dựng (Q10, Q12) | `t2.css:189, 817-821` |
| Q4 | **Route** (tìm theo `name:`, không theo số dòng — T2-F1 sửa `app_router.dart` trước): xoá 2 route top-level `name: 'products.items.pcc.checklist'` và `'products.items.pcc.change-history'` — chúng khai báo **trước** ShellRoute nên sẽ khớp trước. Thêm vào `routes:` của `GoRoute(name: 'products.items.pcc')` (`:productId`) trong khu Sản phẩm: `GoRoute(path: 'checklist', parentNavigatorKey: rootNavigatorKey, redirect: <giữ>, pageBuilder: (c, s) => ProductSubroutePage(key: s.pageKey, maxWidth: 560, child: ProductReadinessChecklistPage(...)))`, tương tự `change-history` (`maxWidth: 880`). **Chỉ 2 route này** ở F2; SP-05…13 vẫn top-level tới T2-F3/F4. `/products/items/:productId/view` (trợ lý AI `assistant_open_target.dart:8`, màn tạo khi trùng mã `product_guided_create_page.dart:74`) giữ nguyên, **thêm 2 route con** (`view/checklist`, `view/change-history`, cũng `parentNavigatorKey: rootNavigatorKey`; cùng trang, nhưng thiếu `extra` thì `redirect` về `/products/items/:productId/view` — không rời ngữ cảnh mở từ trợ lý AI; `name` thêm hậu tố `.view`) — PCC mở ở `/view` đẩy màn con theo **đường dẫn gốc của chính nó** (`ProductPccLocation.base`, Q5) để không dựng thêm khung StoreShell + PCC thứ hai dưới hộp thoại | `name` giữ (`products.items.pcc.checklist`, `products.items.pcc.change-history`) |
| Q5 | **Tải lại khi quay về — một cơ chế**: PCC ghi `base` = đường dẫn của chính nó lúc gắn (`/products/items/$id` hoặc `/products/items/$id/view`, lấy từ `GoRouterState.of(context).matchedLocation`) vào `ProductPccLocation` (InheritedWidget); màn con đẩy `'$base/<x>'` (2 route mới) hoặc đường dẫn top-level hiện có (SP-05…13). `ProductSubrouteReturnListener` nghe `GoRouter.of(context).routerDelegate`; khi đường dẫn trước **dài hơn và bắt đầu bằng** `/products/items/$id/` (khác `base`) và đường dẫn mới == `base`, phần thêm không phải `change-history` (kể cả `view/change-history`) và không phải đúng `view` (đóng PCC `/view` về PCC của khu không tính là "quay về" — tránh tải thừa) → `cubit.loadControlCenter(id)` + `onMutated?.call()`. Tải lại giữ nội dung đang hiện (Q14). **Bỏ** `_reloadAfterPush` và `await push` + `_reload` trong `ProductControlCenterBody` (cả 9 màn con, kể cả top-level) — nếu giữ cả hai sẽ tải 2 lần. Nút Back trình duyệt = đổi URL, nên cũng tải lại. `_openNoteEdit` bỏ nhánh `didChange` (listener lo) | Browser Back không hoàn tất future của `push` một cách tin cậy |
| Q6 | **Nhãn trạng thái** `productStatusBadge({required bool loaded, required ProductBusinessStatus status, required bool ready}) → ({String label, VComponentTone tone})?` (← `statusBadge`, `pcc.js:42-46`): `loaded` = **đã có dữ liệu** (`state.controlCenter != null`), không phải `status == success` — chưa có dữ liệu (lần mở đầu đang tải / lỗi) → null (không nhãn); đang tải lại khi đã có dữ liệu → nhãn theo dữ liệu đang hiện (review 2026-12-08); `inactive` → ("Ngừng KD", neutral); ready → ("Sẵn sàng bán", success); còn lại → ("Thiếu dữ liệu", danger). Bỏ "Đã xóa" và `fallbackIsSoftDeleted` | TH-02 US-03.1 FR-01, P-01/P-04/P-07; README điểm 39, 41 |
| Q7 | **Banner "Cần bổ sung (N)": N = số blocker bắt buộc** (bỏ `missing_image`); không còn blocker bắt buộc → không banner (kể cả thiếu ảnh). **Sửa so với prototype** (`pccPane` đếm cả ảnh, ca `pcc__ready-no-image` vẽ "Cần bổ sung (1)" — chính ca đó ghi là lỗi Flutter "nói ngược nhau", README điểm 40) | TH-02 US-03.1 AC-02 (nguồn chuẩn) |
| Q8 | **Checklist** chia 2 phần (TH-02 US-03.6 FR-01): "Cần bổ sung (N)" = blocker bắt buộc đánh số 1…N; nếu thiếu ảnh thêm khối thứ hai "Nên bổ sung" với dòng ảnh (icon `image` thay số). Tiêu đề phụ hộp thoại web "<tên> · Cần bổ sung (N)" cùng N. Không còn mục nào → "Sản phẩm đã sẵn sàng vận hành." — **mặc định Claude chọn** (prototype chỉ có 1 danh sách vì đếm cả ảnh) | Để N ở banner = N ở checklist (Q7) |
| Q9 | Checklist giữ hành vi chạm CTA (`product_readiness_checklist_page.dart:43-140`): thiếu ĐVT mà bấm giá / khung giá → toast vàng "Vui lòng thiết lập đơn vị cơ sở trước."; các mục khác `push` màn con rồi `pop` checklist khi về (`canPop` mới pop). Câu CTA từ `ctaLabel` (← `pcc.js:239-240`) | Giữ hành vi (test `b2_*` có sẵn) |
| Q10 | **PCC web** `ProductDetailPane` (← `pccPane`, `pcc-web.js:40-78`) thay `VPageScaffold` khi `isWideLayout`: đầu ngăn (ảnh 56, tên `headingH2` 22/32 w700 ls −0.3 1 dòng `…`, nhãn Q6, dòng "Giá niêm yết: … · Tồn (…): …", nút × 40 → `go('/products/items')`, tooltip "Đóng") — **thay nút × tạm của T2-F1 Q16**; thân cuộn đệm 20/24/32 khe 16: banner Q7, nhóm "Thông tin sản phẩm" (Hồ sơ, Ảnh, Đơn vị, từng nhóm bổ sung, Ghi chú), nhóm "Giá & tồn kho" (Giá cơ sở, Khung giá, Tồn kho), nhóm không tiêu đề (Lịch sử thay đổi), `_PaneDangerZone` (← `webDanger`) | `pcc-web.js:1-78`; ảnh `proto-pcc__*-1280` |
| Q11 | **PCC iPhone** `ProductControlCenterNarrow` (← `pccPage` nhánh `!split` + `pccMobileBody`, `pcc.js:129-153, 160-194`): `VPageScaffold(title: tên headingH3 bold, leading ← arrowBack (pop / go), actions: nhãn Q6 + đệm phải 12)`; thân: thẻ đầu (ảnh 64, tên 16 w700, "Giá niêm yết: …", "Tồn (…): …"), banner Q7 + khe 16, nhóm "Thông tin" / "Giá & tồn kho" / Lịch sử (dòng 52: tên trái + phụ, giá trị phải `max 50%` 1 dòng, thiếu → `danger` w600, `›`), "Nâng cao" gập viền đứt | `pcc.js:124-153`; ảnh `proto-pcc__*-390` |
| Q12 | Giá trị dòng iPhone (← `pccMobileBody`): Hồ sơ = SKU / "Chưa có mã SKU" (thiếu → đỏ); Ảnh = "n ảnh"; Đơn vị = tên ĐVT cơ sở / "Thiếu" (đỏ); nhóm bổ sung = "điền/tổng", phụ "Thiếu thông tin bắt buộc" (đỏ) khi `hasRequiredMissing`; Ghi chú = "Đã điền" / "Chưa có"; Giá cơ sở = tiền / "Thiếu" (đỏ); Khung giá = giá niêm yết, phụ "Sàn <tiền> · <tên khung | Giá riêng>"; thiếu → "Thiếu" (đỏ); **`isPendingCalculation` → "Chờ giá cơ sở", phụ "Đã cấu hình"** (mặc định Claude chọn — prototype không có ca này); Tồn kho = "n <ĐVT>"; Lịch sử = "dd/MM" + phụ tiêu đề mục mới nhất / "Chưa có". Dòng phụ web (← `pccPane`): giữ chữ hiện tại của các section (`_priceBandSubtitle`, `_subtitleFor`, "Thiếu Giá cơ sở định giá"…) | `pcc.js:136-150`, `pcc-web.js:57-69` |
| Q13 | Dòng web có nút chữ bên phải ("Sửa" / "Xem tồn kho" / "Xem", ← `.t2d-link`) **và** cả dòng chạm được (`InkWell`, hover `neutral50`); iPhone cả dòng chạm được, không nút chữ. `Semantics(button, label: '<tiêu đề>, <giá trị>')`. Hồ sơ / Ảnh / Đơn vị / Giá cơ sở (`basePrice.canEdit`) / Khung giá / Tồn kho / Ghi chú / nhóm bổ sung / Lịch sử mở màn như cũ (`push` + extra hiện có) | Giữ hành vi 5-W |
| Q14 | **Khung xương / P-07 chỉ khi chưa có dữ liệu** (`controlCenter == null`, lần mở đầu). `loadControlCenter` giữ `controlCenter` cũ khi phát `loading`, nên **tải lại** (về từ màn con Q5, mở checklist, sau ngừng / kinh doanh lại, sau lỗi `version` Q21) giữ nguyên đầu ngăn, nhãn, các dòng và vị trí cuộn — không nhấp nháy khung xương. Tải lại **lỗi khi đã có dữ liệu** → toast danger `state.errorMessage`, giữ nội dung (review 2026-12-08). Đang tải lần đầu (P-01): tiêu đề lấy từ dòng danh sách (`initialProduct`; mở bằng URL không có → không tiêu đề, ca `pcc__loading-deeplink`), không nhãn; thân khung xương — web 3 khối (`[35,70,60,65,55]`, `[35,60,70,50]`, `[45]` %), iPhone 4 khối (`[60,40,30]`, `[70,55,65,50]`, `[60,45,55]`, `[50]` %) vạch cao 14 bo 4 trong thẻ viền `borderDefault` bo 12 đệm 16 khe 14 (`.t2-skelcard`). Lỗi (P-07): `_PccErrorView` (← `.t2-retry` + `.t2-centertext`: câu `state.errorMessage` `bodyDefault` w500 `textSecondary` canh giữa — **không** tiền tố "Lỗi:" như danh sách — khe 16, `VButton.secondary` "Thử lại" → `loadControlCenter`); không nhãn, không ảnh / dòng phụ ở đầu ngăn | TH-02 P-01, P-07; `t2.css:1548-1549` |
| Q15 | **Sản phẩm đã xoá mở bằng URL** (Back trình duyệt sau khi xoá): `get_product_control_center` lọc `business_status <> 'soft_deleted'` và ném `product not found` (`20260725019…:545-548`) → P-07 "Sản phẩm không tồn tại hoặc đã bị xoá." + "Thử lại", không có dòng sửa. Test ở Task 3 | TH-02 US-03.1 FR-04 |
| Q16 | **Nâng cao**: web `_PaneDangerZone` (← `webDanger`, `.t2dz-*`): dòng chân 48 không khung, gạch trên `borderStrong`, "Nâng cao" + dòng phụ `dangerSubtitle` + chevron; mở → dòng 44 icon 18 chữ `danger` ("Ngừng kinh doanh" `ban` / "Kinh doanh lại" `play`, "Xoá sản phẩm" `delete`), gạch giữa, hover `dangerBg`. iPhone (← `.t2pm-adv`): khung viền đứt `borderStrong` bo 12 (dùng `CustomPaint` đứt nét 4/3), mở → viền liền `borderDefault` nền `surface`, dòng 48 chữ `danger` w600 icon 20. Mặc định gập; trạng thái gập / mở giữ trong State trang | `pcc-web.js:28-38`, `pcc.js:146-149`, memory "Ẩn hành động nguy hiểm" |
| Q17 | **Xác nhận vòng đời / xoá rẽ theo `isWideLayout`, không dùng `showVAdaptiveSheet`** (hàm này đổi ở 1024 → cửa sổ 840–1023 sẽ ra sheet đáy trên ngăn web). `showProductLifecycleConfirm(context, {required ProductLifecycleKind kind, required ProductLifecycleProduct product, required VoidCallback onConfirm, List<ProductBusinessStatusWarningDto>? warnings})` (chữ ký như Task 5): rộng → `showDialog` + `ProductLifecycleDialog` (← `lifecycleDialog`, 520); hẹp → `showVBottomSheet(title)` + `ProductLifecycleSheet` (← `withProduct` + `deactivateSheet` / `reactivateSheet`, 2 nút dọc). `ProductDeleteConfirmDialog.show` rẽ cùng cách, 5 trạng thái (đang kiểm tra: vòng 18 + "Đang kiểm tra điều kiện..." bên phải thẻ sản phẩm, chân chỉ "Huỷ"; xác nhận; lưu ý; không xoá được: chỉ "Đóng"; đang xoá: vòng + "Đang xóa...", không chân, không đóng được) | `pcc-web.js:83-107`, `pcc.js:196-235`; ảnh `proto-pcc-sheet__*` |
| Q18 | `ProductLifecycleProduct({required String name, String? sku, String? imageUrl, String stockText})` dựng từ `ProductControlCenterDto` (thẻ iPhone: "SKU / Chưa có mã SKU · Tồn n <ĐVT>"; thẻ web: tên + SKU nếu có). Nút "Kinh doanh lại" vẫn đỏ, icon hộp web tone danger (giữ như prototype + Flutter) | `pcc.js:214-219`, `main.js` `WEB_LC` |
| Q19 | Xoá xong: web → `onMutated` (tải lại danh sách) + `context.go('/products/items')` + toast "Sản phẩm đã được xóa thành công." (tiêu đề "Xóa sản phẩm"); hẹp → `pop(true)` (danh sách tải lại khi về, F1). Toast gọi bằng `context` của navigator gốc trước khi điều hướng | Hành vi W5 giữ; bỏ `isSplit` (F1 tạm `isWideLayout`) |
| Q20 | **Bỏ khôi phục** (TH-02 KI-13, US-08.4): xoá `product_restore_confirm_dialog.dart`, `ProductSoftDeleteCubit.restoreProduct`, trạng thái `restoring` / `restored`, `ProductRepository.restore`, `restore` trong fake repo / fake backend, ca restore của parity test và `product_soft_delete_cubit_test.dart`, tham số `onRestore` / `isSoftDeleted` của danger section. **Giữ** `CatalogErrorCodes.productRestoreBlocked` + câu lỗi, nhãn lịch sử "Khôi phục sản phẩm" (dòng lịch sử cũ vẫn có), RPC `restore_product` | Rà luồng 2026-12-06 |
| Q21 | **Sửa kèm — `version`** (TH-02 EP-08 "Mọi thao tác gửi `version`"; app đang gửi `null` vì PCC không trả version): `get_product_control_center` thêm khoá `'version', p.version`; `ProductControlCenterReadModel` / `ProductProfileSummaryDto` thêm `int? version`; `deactivateProduct`, `reactivateProduct`, `deleteProduct` nhận `expectedVersion` từ PCC. Lỗi `staleProductVersion` → toast "Sản phẩm đã được cập nhật ở nơi khác. Vui lòng tải lại." rồi tự `loadControlCenter` | Câu lỗi đã có (`catalog_error_messages.dart:47`) |
| Q22 | **Sửa kèm — lỗi xoá nuốt câu**: `ProductSoftDeleteCubit` `catch (_)` → `catch (e)` + `catalogErrorMessage(e, fallback: <câu cũ>)` cho cả kiểm tra điều kiện và xoá | Không thì câu `version` (Q21) không bao giờ hiện |
| Q23 | **Sửa kèm — lịch sử ghi tên người** (TH-02 US-08.5 FR-02 "bởi `<tên người>`"; README điểm 61): `get_product_change_history` (định nghĩa mới nhất `20260717007_catalog_product_price_band_change_history_direct.sql:805`) đổi `left(h.actor_id::text, 8)` → `coalesce(iam._member_display_name(h.actor_id), left(h.actor_id::text, 8))` (như Theme 6 `20261125001`). `iam._member_display_name` tạo ở `20261105001` — plpgsql phân giải tên lúc chạy nên `db reset` không lỗi; thêm dòng `-- Depends on: 20261105001_iam_member_display_name` ở đầu file. Dart giữ `?? ''` | KI-01 cũ (`actor_id` = tenant) rơi về 8 ký tự |
| Q24 | **Sửa kèm — giá trị trạng thái thô** (README điểm 62 "active — inactive"): `productHistoryValueText(entry)` đổi giá trị của `statusChanged` / `deactivated` / `reactivated`: `active` → "Đang kinh doanh", `inactive` → "Ngừng kinh doanh", `soft_deleted` → "Đã xoá"; ẩn → "***" (giữ); nối " — " (giữ) | Chữ hệ thống lộ ra người dùng |
| Q25 | **Lịch sử iPhone** (← `historyTimeline`, `pcc.js:271-284`): nhóm theo ngày ICT "dd/MM/yyyy" `bodySmall` w700 `textSecondary`, mỗi ngày một khối viền bo 12 đệm 4/14; dòng lưới giờ 40 · chấm 8 `primary` · [tiêu đề w600, chi tiết (khung giá: từng hàng nhãn trái / giá trị phải w600 + "Nguyên nhân: …"; khác: giá trị Q24, "Lý do: …" nghiêng), "bởi <tên>" `caption` `textMuted`]. **Web** (← `historyDialog`, `pcc-web.js:121-146`): bảng 4 cột 132 · 200 · 1fr · 88 (Thời gian · Thay đổi · Chi tiết · Người làm), hàng đầu nền `neutral50`, khung giá dùng lưới nhãn / giá trị + "Nguyên nhân" `caption`; trống "—" `textMuted`. Đang tải: vòng giữa; lỗi: icon `error` 48 đỏ + câu + "Thử lại"; rỗng: icon `history` 48 `textMuted` + "Chưa có lịch sử thay đổi nào"; tải thêm: vòng cuối | `pcc.js:286-302`, `pcc-web.js:133-146` |
| Q26 | **Sửa kèm — cubit lịch sử**: (a) chặn tải trùng — `loadHistory` bỏ qua khi đang tải (cờ `_loading`); hiện `_onScroll` gọi liên tục khi quá 90 % → nhiều lời cùng `offset`, dòng lặp. Kéo để làm mới (`refresh: true`) **không bị chặn**: tải lại từ `offset 0`, kết quả của lời tải thêm đang dở bị bỏ (so mã lượt tải). (b) trang 2+ lỗi → giữ danh sách, `status: success`, `loadMoreError: message` → toast danger "Không tải thêm được" một lần rồi `clearLoadMoreError()`; cuộn tiếp thì thử lại. Hiện trang 2 lỗi để `failure` + còn dòng + `hasReachedMax == false` → vòng quay mãi, không thử lại được | Như T2-F1 Q12 |
| Q27 | Bỏ: `product_control_center_status_badge`, `_profile_card`, `_readiness_banner`, `_section_card`, `_identity_section`, `_operational_section`, `_custom_fields_section`, `_meta_section`, `_danger_section`, `product_lifecycle_bottom_sheets`, `product_restore_confirm_dialog`, `product_readiness_checklist_body`, `product_change_history_item`, `product_price_band_history_change` (chữ / hàm định dạng chuyển sang `logic/product_control_center_view.dart` + `presentation/utils/product_change_history_formatters.dart` giữ) | Thay bằng widget mới |
| Q28 | Sửa prototype 2026-12-07 (web đã chốt — **báo người dùng**): `main.js` hộp vòng đời / checklist / lịch sử dùng `WIDE` (840) thay `DESKTOP` (1024); sheet của khu nằm ở overlay từ 840 | Thống nhất với quyết định 840 của T2-F1; ảnh `*-900` |

## Ảnh

Nguồn: `tools/proto-final/` chụp lại 2026-12-07 sau Q28 (`node tools/capture.mjs pcc|checklist|history`, 29 ca × 2 khổ = 58 ảnh, 0 lỗi); 840 / 900 chụp bằng `&w=`. Cột Flutter: golden Task 6.

| Ca | Proto 390 | Flutter 390 | Proto 1280 | Flutter 1280 |
|---|---|---|---|---|
| pcc__ready | ![](img/T2-F2/proto-pcc__ready-390.png) | ![](img/T2-F2/flutter-pcc__ready-390.png) | ![](img/T2-F2/proto-pcc__ready-1280.png) | ![](img/T2-F2/flutter-pcc__ready-1280.png) |
| pcc__ready-no-image | ![](img/T2-F2/proto-pcc__ready-no-image-390.png) | ![](img/T2-F2/flutter-pcc__ready-no-image-390.png) | ![](img/T2-F2/proto-pcc__ready-no-image-1280.png) | ![](img/T2-F2/flutter-pcc__ready-no-image-1280.png) |
| pcc__incomplete | ![](img/T2-F2/proto-pcc__incomplete-390.png) | ![](img/T2-F2/flutter-pcc__incomplete-390.png) | ![](img/T2-F2/proto-pcc__incomplete-1280.png) | ![](img/T2-F2/flutter-pcc__incomplete-1280.png) |
| pcc__no-unit | ![](img/T2-F2/proto-pcc__no-unit-390.png) | ![](img/T2-F2/flutter-pcc__no-unit-390.png) | ![](img/T2-F2/proto-pcc__no-unit-1280.png) | ![](img/T2-F2/flutter-pcc__no-unit-1280.png) |
| pcc__inactive | ![](img/T2-F2/proto-pcc__inactive-390.png) | ![](img/T2-F2/flutter-pcc__inactive-390.png) | ![](img/T2-F2/proto-pcc__inactive-1280.png) | ![](img/T2-F2/flutter-pcc__inactive-1280.png) |
| pcc__loading | ![](img/T2-F2/proto-pcc__loading-390.png) | ![](img/T2-F2/flutter-pcc__loading-390.png) | ![](img/T2-F2/proto-pcc__loading-1280.png) | ![](img/T2-F2/flutter-pcc__loading-1280.png) |
| pcc__loading-deeplink | ![](img/T2-F2/proto-pcc__loading-deeplink-390.png) | ![](img/T2-F2/flutter-pcc__loading-deeplink-390.png) | ![](img/T2-F2/proto-pcc__loading-deeplink-1280.png) | ![](img/T2-F2/flutter-pcc__loading-deeplink-1280.png) |
| pcc__error | ![](img/T2-F2/proto-pcc__error-390.png) | ![](img/T2-F2/flutter-pcc__error-390.png) | ![](img/T2-F2/proto-pcc__error-1280.png) | ![](img/T2-F2/flutter-pcc__error-1280.png) |
| pcc__danger-open | ![](img/T2-F2/proto-pcc__danger-open-390.png) | ![](img/T2-F2/flutter-pcc__danger-open-390.png) | ![](img/T2-F2/proto-pcc__danger-open-1280.png) | ![](img/T2-F2/flutter-pcc__danger-open-1280.png) |
| pcc__danger-open-inactive | ![](img/T2-F2/proto-pcc__danger-open-inactive-390.png) | ![](img/T2-F2/flutter-pcc__danger-open-inactive-390.png) | ![](img/T2-F2/proto-pcc__danger-open-inactive-1280.png) | ![](img/T2-F2/flutter-pcc__danger-open-inactive-1280.png) |
| pcc__toast-status | ![](img/T2-F2/proto-pcc__toast-status-390.png) | ![](img/T2-F2/flutter-pcc__toast-status-390.png) | ![](img/T2-F2/proto-pcc__toast-status-1280.png) | ![](img/T2-F2/flutter-pcc__toast-status-1280.png) |
| pcc__toast-created | ![](img/T2-F2/proto-pcc__toast-created-390.png) | ![](img/T2-F2/flutter-pcc__toast-created-390.png) | ![](img/T2-F2/proto-pcc__toast-created-1280.png) | ![](img/T2-F2/flutter-pcc__toast-created-1280.png) |
| pcc-sheet__deactivate | ![](img/T2-F2/proto-pcc-sheet__deactivate-390.png) | ![](img/T2-F2/flutter-pcc-sheet__deactivate-390.png) | ![](img/T2-F2/proto-pcc-sheet__deactivate-1280.png) | ![](img/T2-F2/flutter-pcc-sheet__deactivate-1280.png) |
| pcc-sheet__deactivate-warning | ![](img/T2-F2/proto-pcc-sheet__deactivate-warning-390.png) | ![](img/T2-F2/flutter-pcc-sheet__deactivate-warning-390.png) | ![](img/T2-F2/proto-pcc-sheet__deactivate-warning-1280.png) | ![](img/T2-F2/flutter-pcc-sheet__deactivate-warning-1280.png) |
| pcc-sheet__reactivate | ![](img/T2-F2/proto-pcc-sheet__reactivate-390.png) | ![](img/T2-F2/flutter-pcc-sheet__reactivate-390.png) | ![](img/T2-F2/proto-pcc-sheet__reactivate-1280.png) | ![](img/T2-F2/flutter-pcc-sheet__reactivate-1280.png) |
| pcc-sheet__delete-checking | ![](img/T2-F2/proto-pcc-sheet__delete-checking-390.png) | ![](img/T2-F2/flutter-pcc-sheet__delete-checking-390.png) | ![](img/T2-F2/proto-pcc-sheet__delete-checking-1280.png) | ![](img/T2-F2/flutter-pcc-sheet__delete-checking-1280.png) |
| pcc-sheet__delete | ![](img/T2-F2/proto-pcc-sheet__delete-390.png) | ![](img/T2-F2/flutter-pcc-sheet__delete-390.png) | ![](img/T2-F2/proto-pcc-sheet__delete-1280.png) | ![](img/T2-F2/flutter-pcc-sheet__delete-1280.png) |
| pcc-sheet__delete-warning | ![](img/T2-F2/proto-pcc-sheet__delete-warning-390.png) | ![](img/T2-F2/flutter-pcc-sheet__delete-warning-390.png) | ![](img/T2-F2/proto-pcc-sheet__delete-warning-1280.png) | ![](img/T2-F2/flutter-pcc-sheet__delete-warning-1280.png) |
| pcc-sheet__delete-blocked | ![](img/T2-F2/proto-pcc-sheet__delete-blocked-390.png) | ![](img/T2-F2/flutter-pcc-sheet__delete-blocked-390.png) | ![](img/T2-F2/proto-pcc-sheet__delete-blocked-1280.png) | ![](img/T2-F2/flutter-pcc-sheet__delete-blocked-1280.png) |
| pcc-sheet__deleting | ![](img/T2-F2/proto-pcc-sheet__deleting-390.png) | ![](img/T2-F2/flutter-pcc-sheet__deleting-390.png) | ![](img/T2-F2/proto-pcc-sheet__deleting-1280.png) | ![](img/T2-F2/flutter-pcc-sheet__deleting-1280.png) |
| pcc-sheet__toast-deleted | ![](img/T2-F2/proto-pcc-sheet__toast-deleted-390.png) | ![](img/T2-F2/flutter-pcc-sheet__toast-deleted-390.png) | ![](img/T2-F2/proto-pcc-sheet__toast-deleted-1280.png) | ![](img/T2-F2/flutter-pcc-sheet__toast-deleted-1280.png) |
| checklist__blockers | ![](img/T2-F2/proto-checklist__blockers-390.png) | ![](img/T2-F2/flutter-checklist__blockers-390.png) | ![](img/T2-F2/proto-checklist__blockers-1280.png) | ![](img/T2-F2/flutter-checklist__blockers-1280.png) |
| checklist__no-unit-toast | ![](img/T2-F2/proto-checklist__no-unit-toast-390.png) | ![](img/T2-F2/flutter-checklist__no-unit-toast-390.png) | ![](img/T2-F2/proto-checklist__no-unit-toast-1280.png) | ![](img/T2-F2/flutter-checklist__no-unit-toast-1280.png) |
| checklist__empty | ![](img/T2-F2/proto-checklist__empty-390.png) | ![](img/T2-F2/flutter-checklist__empty-390.png) | ![](img/T2-F2/proto-checklist__empty-1280.png) | ![](img/T2-F2/flutter-checklist__empty-1280.png) |
| history__loaded | ![](img/T2-F2/proto-history__loaded-390.png) | ![](img/T2-F2/flutter-history__loaded-390.png) | ![](img/T2-F2/proto-history__loaded-1280.png) | ![](img/T2-F2/flutter-history__loaded-1280.png) |
| history__more | ![](img/T2-F2/proto-history__more-390.png) | ![](img/T2-F2/flutter-history__more-390.png) | ![](img/T2-F2/proto-history__more-1280.png) | ![](img/T2-F2/flutter-history__more-1280.png) |
| history__loading | ![](img/T2-F2/proto-history__loading-390.png) | ![](img/T2-F2/flutter-history__loading-390.png) | ![](img/T2-F2/proto-history__loading-1280.png) | ![](img/T2-F2/flutter-history__loading-1280.png) |
| history__empty | ![](img/T2-F2/proto-history__empty-390.png) | ![](img/T2-F2/flutter-history__empty-390.png) | ![](img/T2-F2/proto-history__empty-1280.png) | ![](img/T2-F2/flutter-history__empty-1280.png) |
| history__error | ![](img/T2-F2/proto-history__error-390.png) | ![](img/T2-F2/flutter-history__error-390.png) | ![](img/T2-F2/proto-history__error-1280.png) | ![](img/T2-F2/flutter-history__error-1280.png) |

Bề ngang khác:

| Ca | Prototype | Flutter |
|---|---|---|
| history__loaded 840 (lề 16) | — | ![](img/T2-F2/flutter-history__loaded-840.png) |
| pcc__ready 840 (ngăn đè, F1) | ![](img/T2-F2/proto-pcc__ready-840.png) | ![](img/T2-F2/flutter-pcc__ready-840.png) |
| pcc__ready 900 | ![](img/T2-F2/proto-pcc__ready-900.png) | ![](img/T2-F2/flutter-pcc__ready-900.png) |
| pcc-sheet__deactivate 900 (hộp thoại, không phải sheet) | ![](img/T2-F2/proto-pcc-sheet__deactivate-900.png) | ![](img/T2-F2/flutter-pcc-sheet__deactivate-900.png) |
| checklist__blockers 900 | ![](img/T2-F2/proto-checklist__blockers-900.png) | ![](img/T2-F2/flutter-checklist__blockers-900.png) |
| history__loaded 900 | ![](img/T2-F2/proto-history__loaded-900.png) | ![](img/T2-F2/flutter-history__loaded-900.png) |

Lệch có chủ đích (ghi khi so ảnh): `ready-no-image` không banner (Q7); checklist có khối "Nên bổ sung" (Q8); lịch sử ghi tên người + trạng thái bằng chữ (Q23, Q24); nhãn "Ngừng KD" (Q6).

## Code prototype (chép nguyên văn)

### Hàm thuần — `app/pcc.js:18-73`

```js
/** ReadinessBlocker.* (data/models/product_readiness.dart). */
export const BLOCKER_MSG = {
  missing_base_unit: 'Thiếu đơn vị cơ sở', missing_image: 'Chưa có ảnh sản phẩm', missing_price: 'Thiếu giá',
  missing_price_band: 'Thiếu khung giá bán', missing_required_custom_fields: 'Thiếu thông tin bổ sung bắt buộc',
};

/**
 * ProductReadinessEvaluator.compute: blocker theo thứ tự đơn vị → ảnh → giá cơ sở → khung giá → trường bắt buộc.
 * Trạng thái "Sẵn sàng bán" bỏ qua blocker ảnh, nhưng danh sách blocker (và số trên banner "Cần bổ sung") vẫn đếm ảnh.
 */
export function evaluate(f) {
  const b = [];
  if (!f.unit) b.push('missing_base_unit');
  if (!f.images) b.push('missing_image');
  if (f.basePrice == null) b.push('missing_price');
  if (!f.band) b.push('missing_price_band');
  if (f.cfMissing) b.push('missing_required_custom_fields');
  return { ready: b.filter((c) => c !== 'missing_image').length === 0, blockers: b };
}

/**
 * ProductControlCenterStatusBadge (TH-02 P-01…P-04, sửa 2026-12-06): đang tải / lỗi → không có nhãn (null);
 * ngừng KD → "Ngừng KD"; sẵn sàng → "Sẵn sàng bán"; còn lại → "Thiếu dữ liệu". Sản phẩm đã xoá không còn mở được (bỏ khôi phục 2026-12-06).
 */
export function statusBadge({ inactive = false, ready, loaded = true }) {
  if (!loaded) return null;
  if (inactive) return ['Ngừng KD', 'neutral'];
  return ready ? ['Sẵn sàng bán', 'success'] : ['Thiếu dữ liệu', 'danger'];
}

/** Dòng phụ của "Nâng cao": đang KD → "Ngừng kinh doanh · Xoá sản phẩm"; ngừng KD → "Kinh doanh lại · Xoá sản phẩm". */
export const dangerSubtitle = (p) => (p.status === 'inactive' ? 'Kinh doanh lại · Xoá sản phẩm' : 'Ngừng kinh doanh · Xoá sản phẩm');

/** _priceBandSubtitle (operational section). */
export function priceBandSubtitle(band, unit) {
  if (!band) return 'Thiếu khung giá bán';
  const list = band.list != null ? `Niêm yết: ${money(band.list)}` : 'Niêm yết: --';
  const floor = band.floor != null ? `Sàn: ${money(band.floor)}` : 'Sàn: --';
  const u = unit ? ` · Đơn vị: ${unit}` : '';
  const meta = band.custom ? ' · Giá riêng' : band.rule ? ` · ${band.rule}` : '';
  return `${list} · ${floor}${u}${meta}`;
}

/** ProductControlCenterProfileCard: "Tồn (<đơn vị | cơ sở>): n" + " (Hết hàng)" khi 0. */
export const profileStockText = (stock, unit) => `Tồn (${unit || 'cơ sở'}): ${stock ?? 0}${stock === 0 ? ' (Hết hàng)' : ''}`;

/** formatProductChangeHistoryDateTime: "yyyy-MM-dd HH:mm" (giờ ICT). */
export const historyDate = (iso) => iso.replace('T', ' ').slice(0, 16);

/** ProductChangeHistoryItem: giá trị trước / sau nối bằng " — " (khung giá dùng " → "); ẩn → "***". */
export function valueLine(e) {
  const b = e.masked ? '***' : e.before;
  const a = e.masked ? '***' : e.after;
  if (b != null && a != null) return `${b} — ${a}`;
  return b ?? a ?? '';
}
```

### PCC iPhone — `app/pcc.js:113-194`

```js
/** Banner tự vẽ: đệm 16, warningBg, viền warning 30%, bo 12; icon error 24 + khe 8 + ["Cần bổ sung (n)" bold, khe 4, câu bodySmall] — cả hai chữ warning. */
export const readinessBanner = (n) => `<div class="t2-readybanner">${icon('error')}<span><b>Cần bổ sung (${n})</b>${gap(4)}<span>Bấm để xem checklist và bổ sung từng mục.</span></span></div>`;

/** ProductControlCenterDangerSection: đầu (đệm 16, dangerBg, viền danger 30%, bo 12) + phần mở (nền surface, viền 3 cạnh) với dòng đệm 16: icon 20 + khe 16 + nhãn bodyDefault — tất cả chữ đỏ. */
export function dangerSection(p, open) {
  const sub = dangerSubtitle(p);
  const item = (ic, l) => `<span class="t2-danger__item">${icon(ic)}<span>${esc(l)}</span></span>`;
  const items = `${p.status === 'active' ? item('ban', 'Ngừng kinh doanh') : item('play', 'Kinh doanh lại')}<i class="t2-danger__div"></i>${item('trash', 'Xoá sản phẩm')}`;
  return `<div class="t2-danger${open ? ' is-open' : ''}"><button type="button" class="t2-danger__head">${iconBox({ ic: 'error', cls: 't2-ibox--dangerline' })}<span><b>Nâng cao</b>${gap(4)}<span>${esc(sub)}</span></span>${icon(open ? 'chevronUp' : 'chevronDown')}</button>${open ? `<div class="t2-danger__body">${items}</div>` : ''}</div>`;
}

/**
 * PCC iPhone (thiết kế lại, chốt Impeccable Live 2026-12-03): thẻ đầu (ảnh 64 · tên · giá niêm yết · tồn), [banner Cần bổ sung],
 * nhóm dòng "Thông tin" / "Giá & tồn kho" / Lịch sử — mỗi dòng: tên trái, giá trị phải (thiếu → chữ đỏ), ›; chạm dòng để sửa (không nút "Sửa").
 * Đã xoá → dòng sửa bị mờ, không ›. "Ngừng kinh doanh" / "Xoá sản phẩm" KHÔNG hiện sẵn: nằm trong "Nâng cao" gập (viền nét đứt), mở mới thấy.
 */
function pccMobileBody(p, r, o) {
  const row = (t, v, { sub = '', miss = false, lock = false } = {}) => `<li class="${lock ? 'is-lock' : ''}"><span class="t2pm-t">${esc(t)}${sub ? `<small>${esc(sub)}</small>` : ''}</span><span class="t2pm-v${miss ? ' is-miss' : ''}">${esc(v)}</span>${lock ? '' : `<i class="t2pm-chev">${icon('chevronRight')}</i>`}</li>`;
  const group = (title, rows) => `<section class="t2pm-grp">${title ? `<h2>${esc(title)}</h2>` : ''}<ul>${rows.join('')}</ul></section>`;
  const thumb = p.img != null ? `<img src="${photo(p.img)}" alt="">` : `<span class="t2pm-noimg">${icon('image')}</span>`;
  const hero = `<div class="t2pm-hero">${thumb}<div><b>${esc(p.name)}</b><span>${esc(p.band ? `Giá niêm yết: ${money(p.band.list)}` : 'Giá niêm yết: --')}</span><small>${esc(profileStockText(p.stock, p.unit))}</small></div></div>`;
  const band = p.band ? [money(p.band.list), `Sàn ${money(p.band.floor)} · ${p.band.custom ? 'Giá riêng' : p.band.rule}`] : ['Thiếu', ''];
  const info = [
    row('Hồ sơ sản phẩm', p.sku ?? 'Chưa có mã SKU', { miss: !p.sku }),
    row('Ảnh sản phẩm', `${p.images} ảnh`),
    row('Đơn vị đo lường', p.unit || 'Thiếu', { miss: !p.unit }),
    ...p.groups.map((g) => row(g.name, `${g.filled}/${g.total}`, { sub: g.missing ? 'Thiếu thông tin bắt buộc' : '', miss: !!g.missing })),
    row('Ghi chú', p.note ? 'Đã điền' : 'Chưa có'),
  ];
  const price = [
    row('Giá cơ sở', p.basePrice != null ? money(p.basePrice) : 'Thiếu', { miss: p.basePrice == null }),
    row('Khung giá', band[0], { sub: band[1], miss: !p.band }),
    row('Tồn kho', `${p.stock ?? 0}${p.unit ? ` ${p.unit}` : ''}`),
  ];
  const hist = row('Lịch sử thay đổi', p.history ? `${p.history.at.slice(8, 10)}/${p.history.at.slice(5, 7)}` : 'Chưa có', { sub: p.history ? p.history.summary : '' });
  const advSub = dangerSubtitle(p);
  const item = (ic, l) => `<button type="button" class="t2pm-advitem">${icon(ic)}<span>${esc(l)}</span></button>`;
  const items = `${p.status === 'active' ? item('ban', 'Ngừng kinh doanh') : item('play', 'Kinh doanh lại')}${item('trash', 'Xoá sản phẩm')}`;
  const adv = `<div class="t2pm-adv${o.dangerOpen ? ' is-open' : ''}"><button type="button" class="t2pm-adv__head" aria-expanded="${!!o.dangerOpen}"><span><b>Nâng cao</b><small>${esc(advSub)}</small></span>${icon(o.dangerOpen ? 'chevronUp' : 'chevronDown')}</button>${o.dangerOpen ? `<div class="t2pm-adv__body">${items}</div>` : ''}</div>`;
  return `<div class="t2pm-scroll"${o.scrollEnd ? ' data-scroll-end' : ''}>${hero}${r.blockers.length ? `${readinessBanner(r.blockers.length)}${gap(16)}` : ''}${group('Thông tin', info)}${group('Giá & tồn kho', price)}${group('', [hist])}${adv}</div>`;
}

/**
 * ProductControlCenterPage: VPageScaffold(tiêu đề = tên (H3 bold), leading: hẹp → IconButton(arrowBack), web 2 cột → không có;
 * actions: badge nhỏ + đệm phải 16). Thân: cuộn, VPagePadding dọc 16; thẻ tóm tắt, [banner], các thẻ mục cách 8, khu Nâng cao, SafeArea + khe 32.
 * o: { p, loading, error, dangerOpen, scrollEnd }
 */
export function pccPage(o, v, placeWidth, split) {
  const p = o.p;
  const r = evaluate({ unit: p.unit, images: p.images, basePrice: p.basePrice, band: p.band, cfMissing: p.cfMissing });
  const st = statusBadge({ inactive: p.status === 'inactive', ready: r.ready, loaded: !o.loading && !o.error });
  const back = split ? '' : `<button type="button" class="t2-appbar__back" aria-label="Quay lại">${icon('arrowLeft')}</button>`;
  const bar = appBar(o.noTitle ? '' : p.name, { leading: back, actions: st ? `<span class="t2-pccbadge">${badge(st[0], { tone: st[1], small: true })}</span>` : '' });
  let body;
  if (o.error) {
    // P-07: thông báo + "Thử lại" (sửa 2026-12-06).
    body = `<div class="t2-center"><div class="t2-retry"><p class="t2-centertext">${esc(o.error)}</p>${button('Thử lại', { variant: 'secondary' })}</div></div>`;
  } else if (o.loading) {
    // P-01: khung xương thay vòng quay (sửa 2026-12-06).
    const blk = (rows) => `<div class="t2-skelcard">${rows.map((w) => skeleton(14, { w, radius: 4 })).join('')}</div>`;
    body = `<div class="t2-pccscroll" aria-busy="true">${[['60%', '40%', '30%'], ['70%', '55%', '65%', '50%'], ['60%', '45%', '55%'], ['50%']].map(blk).join(gap(12))}</div>`;
  } else if (!split) {
    body = pccMobileBody(p, r, o);
  } else {
    const listText = p.band ? `Giá niêm yết: ${money(p.band.list)}` : 'Giá niêm yết: --';
    const summary = card(`<div class="t2-sum">${bigThumb(p)}<span class="t2-sum__text"><span class="t2-sum__name">${esc(p.name)}</span>${gap(4)}<span>${esc(listText)}</span>${gap(4)}<small>${esc(profileStockText(p.stock, p.unit))}</small></span></div>`);
    const hist = p.history ? `${p.history.summary} · ${p.history.at.slice(0, 10)}` : 'Chưa có lịch sử';
    const cards = [
      sectionCard({ ic: 'clipboard', title: 'Hồ sơ sản phẩm', sub: `${p.sku ?? 'Chưa có mã SKU'} · ${p.barcode ?? 'Chưa có mã vạch'}` }),
      sectionCard({ ic: 'camera', title: 'Ảnh sản phẩm', sub: `${p.images} ảnh` }),
      sectionCard({ ic: 'ruler', title: 'Đơn vị đo lường', sub: p.unit || 'Thiếu đơn vị cơ sở' }),
      sectionCard({ ic: 'inventory', title: 'Tồn kho', sub: `${p.stock ?? 0}${p.unit ? ` ${p.unit}` : ''}`, action: 'Xem tồn kho' }),
      sectionCard({ ic: 'coins', title: 'Giá cơ sở', sub: p.basePrice != null ? money(p.basePrice) : 'Thiếu Giá cơ sở định giá' }),
      sectionCard({ ic: 'tag', title: 'Khung giá', sub: priceBandSubtitle(p.band, p.unit) }),
      ...p.groups.map((g) => sectionCard({ emoji: g.emoji, title: g.name, sub: `${g.filled}/${g.total} trường đã điền`, error: !!g.missing })),
      sectionCard({ ic: 'fileText', title: 'Ghi chú', sub: p.note ? 'Đã điền ghi chú' : 'Chưa có ghi chú' }),
      sectionCard({ ic: 'history', title: 'Lịch sử thay đổi', sub: hist, action: 'Xem' }),
    ].join(gap(8));
    body = `<div class="t2-pccscroll"${o.scrollEnd ? ' data-scroll-end' : ''}>${summary}${r.blockers.length ? `${gap(8)}${readinessBanner(r.blockers.length)}` : ''}${gap(8)}${cards}${gap(8)}${dangerSection(p, o.dangerOpen)}${gap(32)}</div>`;
  }
  return scaffold({ appbar: bar, body, placeWidth, windowWidth: v.width, cls: 't2-page--pcc' });
}
```

(Nhánh `split` cuối `pccPage` — thẻ 2 cột cũ — **không** chép: bỏ ở F1.)

### Sheet vòng đời / xoá iPhone — `app/pcc.js:196-235`

```js
// ---------------------------------------------------------------- sheet

/** _VLifecycleBottomSheetContent: SafeArea + đệm 20; câu bodyDefault textSecondary; [hộp "Cần xác nhận"]; khe 24; "Huỷ" | khe 16 | nút chính (isDestructive → đỏ). */
const warnList = (title, items, bullet = true) => `${gap(16)}<div class="t2-sheetwarn"><span class="t2-sheetwarn__head">${icon('alert')}<b>${esc(title)}</b></span>${gap(8)}${items.map((m) => `<span class="t2-sheetwarn__row">${bullet ? '<i>• </i>' : ''}<span>${esc(m)}</span></span>`).join('')}</div>`;
/** iPhone (chốt Live 2026-12-03): hai nút xếp dọc đủ ngang — nút chính (đỏ nếu phá huỷ) trên, "Huỷ" dưới. */
const twoButtons = (primary, danger) => `${gap(24)}<div class="t2-lcbtns">${button(primary, { full: true, tone: danger ? 'danger' : '' })}${button('Huỷ', { variant: 'secondary', full: true })}</div>`;
const sheetText = (t) => `<p class="t2-sheettext">${esc(t)}</p>`;

/** Câu của các sheet vòng đời (dùng chung iPhone và hộp thoại web pcc-web.js). */
export const LC_TEXT = {
  deactivate: 'Sản phẩm sẽ không xuất hiện khi tạo đơn mới. Dữ liệu đơn cũ vẫn giữ nguyên. Bạn có thể mở lại bất cứ lúc nào.',
  reactivate: 'Sản phẩm sẽ xuất hiện lại khi tạo đơn và nhập hàng.',
  delete: 'Sản phẩm sẽ được đánh dấu đã xoá và không xuất hiện trong danh sách. Đơn hàng cũ vẫn giữ nguyên dữ liệu tại thời điểm giao dịch.',
  blocked: (name) => `Sản phẩm "${name}" không thể xóa vì:`,
};
export { warnList };

/** iPhone (chốt Live 2026-12-03): thẻ sản phẩm nhỏ (ảnh 44 · tên · SKU · tồn) đầu nội dung sheet vòng đời — chắc đang thao tác đúng sản phẩm. Bỏ qua hàng đang tải. */
export function withProduct(html, p) {
  if (html.includes('t2-loadrow')) return html;
  const th = p.img != null ? `<img src="${photo(p.img)}" alt="">` : `<span class="t2-lcprod__noimg">${icon('image')}</span>`;
  const card = `<div class="t2-lcprod">${th}<span><b>${esc(p.name)}</b><small>${esc(`${p.sku ?? 'Chưa có mã SKU'} · Tồn ${p.stock ?? 0}${p.unit ? ` ${p.unit}` : ''}`)}</small></span></div>`;
  return html.replace('<div class="t2-lc">', `<div class="t2-lc">${card}`);
}

export function deactivateSheet(warnings = []) {
  return `<div class="t2-lc">${sheetText(LC_TEXT.deactivate)}${warnings.length ? warnList('Cần xác nhận', warnings) : ''}${twoButtons('Ngừng kinh doanh', true)}</div>`;
}
/** Kinh doanh lại: cùng khuôn, isDestructive true → nút chính cũng đỏ. */
export const reactivateSheet = () => `<div class="t2-lc">${sheetText(LC_TEXT.reactivate)}${twoButtons('Kinh doanh lại', true)}</div>`;

/** ProductDeleteConfirmDialog: đang kiểm tra / đang xoá → Row(min)[CircularProgressIndicator 36, khe 16, VText]; xác nhận → câu + [hộp "Lưu ý"] + "Huỷ" | "Xoá sản phẩm" đỏ. */
export const loadingRow = (label) => `<div class="t2-lc"><span class="t2-loadrow"><span class="t2-spin t2-spin--material"></span><span>${esc(label)}</span></span></div>`;
export function deleteSheet(warnings = []) {
  return `<div class="t2-lc">${sheetText(LC_TEXT.delete)}${warnings.length ? warnList('Lưu ý', warnings) : ''}${twoButtons('Xoá sản phẩm', true)}</div>`;
}
/** Không xoá được: câu + từng lý do (icon error 16 + bodySmall đỏ, đệm dọc 4) + khe 24 + "Đóng" secondary đầy ngang. */
export function deleteBlockedSheet(name, issues) {
  return `<div class="t2-lc">${sheetText(LC_TEXT.blocked(name))}${gap(12)}${issues.map((m) => `<span class="t2-issue">${icon('error')}<span>${esc(m)}</span></span>`).join('')}${gap(24)}${button('Đóng', { variant: 'secondary', full: true })}</div>`;
}
```

### Checklist + lịch sử iPhone — `app/pcc.js:237-302`

```js
// ---------------------------------------------------------------- SP-21 checklist

const CTA = { missing_base_unit: 'Thiết lập đơn vị', missing_image: 'Quản lý ảnh', missing_price: 'Thiết lập giá cơ sở', missing_price_band: 'Thiết lập giá', missing_required_custom_fields: 'Cập nhật trường' };
export const ctaLabel = (code) => CTA[code] ?? null;

/**
 * ProductReadinessChecklistPage: VPageScaffold("Sẵn sàng vận hành", ‹ mặc định). Chỉ liệt kê blocker (không liệt kê mục đã xong):
 * ô đệm 16, surface, bo 8, viền borderDefault; icon error_outline 20 warning, khe 12, câu bodyDefault, TextButton CTA bodySmall w600 primary. Cách 8.
 * Không blocker → "Sản phẩm đã sẵn sàng vận hành." canh giữa.
 */
export function checklistPage(blockers, v, toastMsg = '') {
  // iPhone (chốt Live 2026-12-03): "Cần bổ sung (n)" + một khối danh sách đánh số; mỗi dòng: số trong vòng vàng · câu thiếu · CTA chữ xanh có ›.
  const body = blockers.length
    ? `<div class="t2ck"><p class="t2ck-head">Cần bổ sung (${blockers.length})</p><ol class="t2ck-list">${blockers.map((c, i) => `<li><i class="t2ck-n">${i + 1}</i><b>${esc(BLOCKER_MSG[c])}</b>${ctaLabel(c) ? `<button type="button">${esc(ctaLabel(c))}${icon('chevronRight')}</button>` : ''}</li>`).join('')}</ol></div>`
    : '<div class="t2-center"><p class="t2-centertext">Sản phẩm đã sẵn sàng vận hành.</p></div>';
  const page = scaffold({ appbar: appBar('Sẵn sàng vận hành', { back: true }), body, placeWidth: v.width, windowWidth: v.width });
  const t = toastMsg ? toast('warning', 'Yêu cầu', toastMsg, { bottom: 14 + (v.device === 'iphone' ? 34 : 0) }) : '';
  return `<div class="t2-area">${page}${t}</div>`;
}

// ---------------------------------------------------------------- SP-22 lịch sử thay đổi

/** ProductChangeHistoryItem: margin đáy 12, đệm 16, surface, bo 12, viền borderDefault; [tóm tắt bold | ngày bodySmall], khe 4 giá trị, [khe 4 "Lý do: …" nghiêng], khe 4 "bởi <8 ký tự mã>". */
function historyItem(e) {
  if (e.kind === 'band') {
    return `<div class="t2-hist"><div class="t2-hist__head"><b>${esc(e.title)}</b><span>${esc(historyDate(e.at))}</span></div>${gap(12)}
      ${e.rows.map(([l, val]) => `<div class="t2-hist__row"><span>${esc(l)}</span><b>${esc(val)}</b></div>`).join(gap(8))}
      ${gap(12)}<small>Nguyên nhân: ${esc(e.cause)}</small>${gap(4)}<small>bởi ${esc(e.actor)}</small></div>`;
  }
  const val = valueLine(e);
  return `<div class="t2-hist"><div class="t2-hist__head"><b>${esc(e.summary)}</b><span>${esc(historyDate(e.at))}</span></div>
    ${val ? `${gap(4)}<p class="t2-hist__val">${esc(val)}</p>` : ''}${e.reason ? `${gap(4)}<p class="t2-hist__val"><i>Lý do: ${esc(e.reason)}</i></p>` : ''}${gap(4)}<small>bởi ${esc(e.actor)}</small></div>`;
}

/**
 * iPhone (chốt Live 2026-12-03): dòng thời gian theo ngày — tiêu đề ngày dd/MM/yyyy, mỗi ngày một khối;
 * dòng: giờ HH:mm · chấm xanh · [tóm tắt đậm, chi tiết (khung giá: từng hàng nhãn | giá trị + "Nguyên nhân"), "bởi <mã>"].
 */
function historyTimeline(list) {
  const day = (at) => `${at.slice(8, 10)}/${at.slice(5, 7)}/${at.slice(0, 4)}`;
  const detail = (e) => {
    if (e.kind === 'band') return `<div class="t2ht-rows">${e.rows.map(([l, val]) => `<div><span>${esc(l)}</span><b>${esc(val)}</b></div>`).join('')}</div><small class="t2ht-cause">Nguyên nhân: ${esc(e.cause)}</small>`;
    const val = valueLine(e);
    return `${val ? `<p class="t2ht-val">${esc(val)}</p>` : ''}${e.reason ? `<p class="t2ht-val"><i>Lý do: ${esc(e.reason)}</i></p>` : ''}`;
  };
  const days = [...new Set(list.map((e) => e.at.slice(0, 10)))];
  return days.map((d) => `<section class="t2ht-day"><h2>${day(d)}</h2><ol>${list.filter((e) => e.at.startsWith(d)).map((e) => `<li><time>${esc(historyDate(e.at).slice(11))}</time><i class="t2ht-dot"></i><div><b>${esc(e.kind === 'band' ? e.title : e.summary)}</b>${detail(e)}<small>bởi ${esc(e.actor)}</small></div></li>`).join('')}</ol></section>`).join('');
}

/**
 * ProductChangeHistoryPage: VPageScaffold("Lịch sử thay đổi", subtitle tên sản phẩm, leading arrowBack). Đang tải: vòng Material giữa.
 * Lỗi (chưa có dòng): icon error 48 đỏ, khe 16, câu, khe 16, "Thử lại" secondary. Rỗng: icon history 48 textMuted + "Chưa có lịch sử thay đổi nào".
 * Danh sách đệm 16; chưa hết → thêm vòng xoay cuối (đệm 16).
 */
export function historyPage(kind, v) {
  let body;
  if (kind === 'loading') body = '<div class="t2-center"><span class="t2-spin t2-spin--material"></span></div>';
  else if (kind === 'error') body = `<div class="t2-center"><div class="t2-histstate">${icon('error')}${gap(16)}<p>Đã xảy ra lỗi. Vui lòng thử lại.</p>${gap(16)}${button('Thử lại', { variant: 'secondary' })}</div></div>`;
  else if (kind === 'empty') body = `<div class="t2-center"><div class="t2-histstate is-empty">${icon('history')}${gap(16)}<p>Chưa có lịch sử thay đổi nào</p></div></div>`;
  else {
    const more = kind === 'more' ? '<div class="t2-pad16c"><span class="t2-spin t2-spin--material"></span></div>' : '';
    body = `<div class="t2-histlist t2ht"${kind === 'more' ? ' data-scroll-end' : ''}>${historyTimeline(HIST)}${more}</div>`;
  }
  const back = `<button type="button" class="t2-appbar__back" aria-label="Quay lại">${icon('arrowLeft')}</button>`;
  return scaffold({ appbar: appBar('Lịch sử thay đổi', { subtitle: 'Amoxicillin 500mg', leading: back }), body, placeWidth: v.width, windowWidth: v.width });
}
```

(`historyItem` `pcc.js:259-269` là thẻ cũ, không dùng — iPhone dùng `historyTimeline`.)

### Web — `app/pcc-web.js:13-146`

```js
export const DETAIL_WIDTH = 560;

const thumb = (img) => (img != null
  ? `<img class="t2d-thumb" src="${photo(img)}" alt="">`
  : `<span class="t2d-thumb t2d-thumb--empty">${icon('image')}</span>`);

/** Một dòng mục: hộp icon 32 (hoặc emoji nhóm) + tiêu đề / phụ + nút chữ. */
function row({ ic = '', emoji = '', title, sub, action = 'Sửa', error = false, disabled = false }) {
  const mark = emoji
    ? `<span class="t2d-mark t2d-mark--emoji${error ? ' is-error' : ''}" aria-hidden="true">${emoji}</span>`
    : `<span class="t2d-mark" aria-hidden="true">${icon(ic)}</span>`;
  return `<div class="t2d-row${disabled ? '' : ' is-tap'}">${mark}<span class="t2d-row__t"><b>${esc(title)}</b><span>${esc(sub)}</span>${error ? '<em>Thiếu thông tin bắt buộc</em>' : ''}</span><button type="button" class="t2d-link"${disabled ? ' disabled' : ''}>${esc(action)}</button></div>`;
}
const group = (title, rows) => `<section class="t2d-group">${title ? `<h2>${title}</h2>` : ''}${rows.join('')}</section>`;

/**
 * Khối Nâng cao trên web (chốt Impeccable Live 2026-11-30): dòng chân 48 không khung, kẻ mảnh phía trên — "Nâng cao" + dòng phụ + mũi tên.
 * Mở: các hành động thành dòng 44 (icon 18 + nhãn) chữ đỏ như Flutter, kẻ mảnh giữa các dòng. Chữ giữ như dangerSection (pcc.js).
 */
function webDanger(p, open) {
  const sub = dangerSubtitle(p);
  const item = (ic, l) => `<button type="button" class="t2dz-item">${icon(ic)}<span>${esc(l)}</span></button>`;
  const items = [p.status === 'active' ? item('ban', 'Ngừng kinh doanh') : item('play', 'Kinh doanh lại'), item('trash', 'Xoá sản phẩm')];
  return `<div class="t2dz${open ? ' is-open' : ''}"><button type="button" class="t2dz-head" aria-expanded="${!!open}"><b>Nâng cao</b><small>${esc(sub)}</small>${icon(open ? 'chevronUp' : 'chevronDown')}</button>${open ? `<div class="t2dz-body">${items.join('')}</div>` : ''}</div>`;
}

/** Ngăn chi tiết. o: { p, loading, noTitle, error, dangerOpen, scrollEnd }. */
export function pccPane(o, toastHtml = '') {
  const p = o.p;
  const r = evaluate({ unit: p.unit, images: p.images, basePrice: p.basePrice, band: p.band, cfMissing: p.cfMissing });
  const loaded = !o.loading && !o.error;
  const st = statusBadge({ inactive: p.status === 'inactive', ready: r.ready, loaded });
  const name = o.noTitle ? '' : p.name;
  const facts = loaded
    ? `<p><span>${esc(p.band ? `Giá niêm yết: ${money(p.band.list)}` : 'Giá niêm yết: --')}</span><i>·</i><span>${esc(profileStockText(p.stock, p.unit))}</span></p>`
    : '';
  const head = `<header class="t2d-head">${loaded ? thumb(p.img) : ''}<div class="t2d-head__t"><div class="t2d-head__name"><h1>${esc(name)}</h1>${st ? badge(st[0], { tone: st[1], small: true }) : ''}</div>${facts}</div><button type="button" class="t2d-close" aria-label="Đóng">${icon('close')}</button></header>`;

  let body;
  // P-07 lỗi: thông báo + "Thử lại"; P-01 đang tải: khung xương (sửa 2026-12-06).
  if (o.error) body = `<div class="t2d-center"><div class="t2-retry"><p class="t2-centertext">${esc(o.error)}</p>${button('Thử lại', { variant: 'secondary' })}</div></div>`;
  else if (o.loading) body = `<div class="t2d-scroll" aria-busy="true">${[['35%', '70%', '60%', '65%', '55%'], ['35%', '60%', '70%', '50%'], ['45%']].map((rows) => `<div class="t2-skelcard">${rows.map((w) => skeleton(14, { w, radius: 4 })).join('')}</div>`).join('')}</div>`;
  else {
    const hist = p.history ? `${p.history.summary} · ${p.history.at.slice(0, 10)}` : 'Chưa có lịch sử';
    const info = [
      row({ ic: 'clipboard', title: 'Hồ sơ sản phẩm', sub: `${p.sku ?? 'Chưa có mã SKU'} · ${p.barcode ?? 'Chưa có mã vạch'}` }),
      row({ ic: 'camera', title: 'Ảnh sản phẩm', sub: `${p.images} ảnh` }),
      row({ ic: 'ruler', title: 'Đơn vị đo lường', sub: p.unit || 'Thiếu đơn vị cơ sở' }),
      ...p.groups.map((g) => row({ emoji: g.emoji, title: g.name, sub: `${g.filled}/${g.total} trường đã điền`, error: !!g.missing })),
      row({ ic: 'fileText', title: 'Ghi chú', sub: p.note ? 'Đã điền ghi chú' : 'Chưa có ghi chú' }),
    ];
    const price = [
      row({ ic: 'coins', title: 'Giá cơ sở', sub: p.basePrice != null ? money(p.basePrice) : 'Thiếu Giá cơ sở định giá' }),
      row({ ic: 'tag', title: 'Khung giá', sub: priceBandSubtitle(p.band, p.unit) }),
      row({ ic: 'inventory', title: 'Tồn kho', sub: `${p.stock ?? 0}${p.unit ? ` ${p.unit}` : ''}`, action: 'Xem tồn kho' }),
    ];
    body = `<div class="t2d-scroll"${o.scrollEnd ? ' data-scroll-end' : ''}>
      ${r.blockers.length ? readinessBanner(r.blockers.length) : ''}
      ${group('Thông tin sản phẩm', info)}
      ${group('Giá &amp; tồn kho', price)}
      ${group('', [row({ ic: 'history', title: 'Lịch sử thay đổi', sub: hist, action: 'Xem' })])}
      ${webDanger(p, o.dangerOpen)}
    </div>`;
  }
  return `<section class="t2d-pane" style="--t2d-w:${DETAIL_WIDTH}px" aria-label="Chi tiết sản phẩm">${head}${body}${toastHtml}</section>`;
}

/** Khu Sản phẩm web khi đã chọn: bảng thu hẹp | ngăn chi tiết. lv: trạng thái danh sách (có selectedId). */
export const webPccArea = (lv, paneHtml) => `<div class="t2d"><div class="t2d-table">${webListPage(lv)}</div>${paneHtml}</div>`;

// ---------------------------------------------------------------- hộp thoại vòng đời trên web (chốt Impeccable Live 2026-11-30)
// Thay VSheetDialog có thanh tiêu đề: hộp icon 40 (tone) + tiêu đề + câu, nút Đóng; thẻ sản phẩm đang thao tác (ảnh 36, tên, SKU);
// phần thêm (hộp cảnh báo / lý do / vòng tải / lỗi); chân nút canh phải. Chữ lấy từ pcc.js (LC_TEXT, nhãn nút giữ nguyên).

const lcButtons = (primary, danger) => `<button type="button" class="t2-btn t2-btn--secondary"><span>Huỷ</span></button><button type="button" class="t2-btn t2-btn--primary${danger ? ' t2-btn--danger' : ''}"><span>${esc(primary)}</span></button>`;

/**
 * o: { title, p, ic, tone: 'danger' | 'brand', text, extra, primary: [nhãn, đỏ?] | null, closeOnly, loading }
 * loading: chuỗi "Đang …" → vòng tải + chữ nằm bên phải thẻ sản phẩm (chốt Live 2026-11-30); cancelable → chân chỉ có "Huỷ", không thì không có chân.
 */
export function lifecycleDialog(o) {
  const p = o.p;
  const busy = o.loading ? `<span class="t2lc-state"><span class="t2-spin t2-spin--material"></span><em>${esc(o.loading)}</em></span>` : '';
  const prod = `<div class="t2lc-prod">${thumb(p.img)}<span><b>${esc(p.name)}</b>${p.sku ? `<small>${esc(p.sku)}</small>` : ''}</span>${busy}</div>`;
  const text = o.text && !o.loading ? `<p>${esc(o.text)}</p>` : '';
  let foot = '';
  if (o.loading) foot = o.cancelable ? '<button type="button" class="t2-btn t2-btn--secondary"><span>Huỷ</span></button>' : '';
  else if (o.closeOnly) foot = '<button type="button" class="t2-btn t2-btn--secondary"><span>Đóng</span></button>';
  else if (o.primary) foot = lcButtons(o.primary[0], o.primary[1]);
  return `<div class="sh-scrim sh-scrim--dialog"><section class="t2-dialog t2lc${o.loading ? ' is-busy' : ''}" role="dialog" aria-modal="true" aria-label="${esc(o.title)}"${o.loading ? ' aria-busy="true"' : ''}>
    <div class="t2lc-top"><span class="t2lc-ic t2lc-ic--${o.tone || 'danger'}" aria-hidden="true">${icon(o.ic)}</span><div class="t2lc-t"><h2>${esc(o.title)}</h2>${text}</div><button type="button" class="t2lc-close" aria-label="Đóng">${icon('close')}</button></div>
    ${prod}${o.extra ? `<div class="t2lc-extra">${o.extra}</div>` : ''}
    ${foot ? `<div class="t2lc-foot">${foot}</div>` : '<i class="t2-gap" style="height:24px"></i>'}
  </section></div>`;
}

// ---------------------------------------------------------------- SP-21 checklist trên web (chốt Impeccable Live 2026-11-30)
// Không rời khu Sản phẩm: hộp thoại 560 trên bảng + ngăn chi tiết. Đầu: "Sẵn sàng vận hành" + "<tên> · Cần bổ sung (n)" + nút Đóng.
// Mỗi mục: hộp icon cảnh báo 32 + câu + nút viền có › (chữ CTA như checklistPage). Không còn mục → câu giữa hộp.
export function checklistDialog(p, blockers) {
  const sub = blockers.length ? `${esc(p.name)} · Cần bổ sung (${blockers.length})` : esc(p.name);
  const rows = blockers.map((c) => `<div class="t2cl-row"><span class="t2cl-ic" aria-hidden="true">${icon('error')}</span><span class="t2cl-msg">${esc(BLOCKER_MSG[c])}</span>${ctaLabel(c) ? `<button type="button" class="t2-btn t2-btn--secondary t2cl-cta"><span>${esc(ctaLabel(c))}</span>${icon('chevronRight')}</button>` : ''}</div>`).join('');
  const body = blockers.length ? `<div class="t2cl-list">${rows}</div>` : '<p class="t2cl-empty">Sản phẩm đã sẵn sàng vận hành.</p>';
  return `<div class="sh-scrim sh-scrim--dialog"><section class="t2-dialog t2cl" role="dialog" aria-modal="true" aria-label="Sẵn sàng vận hành">
    <div class="t2cl-head"><div><h2>Sẵn sàng vận hành</h2><p>${sub}</p></div><button type="button" class="t2lc-close" aria-label="Đóng">${icon('close')}</button></div>
    ${body}</section></div>`;
}

// ---------------------------------------------------------------- SP-22 lịch sử thay đổi trên web (chốt Impeccable Live 2026-11-30)
// Hộp thoại 880 trên khu Sản phẩm, dạng bảng Thời gian · Thay đổi · Chi tiết · Người làm. Chữ từng mục như historyItem (pcc.js).
const histTitle = (e) => (e.kind === 'band' ? e.title : e.summary);
function histDetail(e) {
  if (e.kind === 'band') return `<dl class="t2hs-kv">${e.rows.map(([l, v]) => `<dt>${esc(l)}</dt><dd>${esc(v)}</dd>`).join('')}</dl><small class="t2hs-meta">Nguyên nhân: ${esc(e.cause)}</small>`;
  const v = valueLine(e);
  const reason = e.reason ? `<small class="t2hs-meta"><i>Lý do: ${esc(e.reason)}</i></small>` : '';
  return v || reason ? `${v ? `<p class="t2hs-val">${esc(v)}</p>` : ''}${reason}` : '<i class="t2hs-none">—</i>';
}
const histRow = (e) => `<div class="t2hs-tr"><time>${esc(historyDate(e.at))}</time><b>${esc(histTitle(e))}</b><div>${histDetail(e)}</div><span class="t2hs-actor">${esc(e.actor)}</span></div>`;

/** kind: loaded | more | loading | error | empty. */
export function historyDialog(kind, name) {
  let body;
  const spin = '<span class="t2-spin t2-spin--material"></span>';
  if (kind === 'loading') body = `<div class="t2hs-state">${spin}</div>`;
  else if (kind === 'error') body = `<div class="t2hs-state is-error">${icon('error')}<p>Đã xảy ra lỗi. Vui lòng thử lại.</p><button type="button" class="t2-btn t2-btn--secondary"><span>Thử lại</span></button></div>`;
  else if (kind === 'empty') body = `<div class="t2hs-state is-empty">${icon('history')}<p>Chưa có lịch sử thay đổi nào</p></div>`;
  else {
    const more = kind === 'more' ? `<div class="t2hs-more">${spin}</div>` : '';
    body = `<div class="t2hs-tr t2hs-tr--head" role="row"><span>Thời gian</span><span>Thay đổi</span><span>Chi tiết</span><span>Người làm</span></div><div class="t2hs-rows"${kind === 'more' ? ' data-scroll-end' : ''}>${HISTORY.map(histRow).join('')}${more}</div>`;
  }
  return `<div class="sh-scrim sh-scrim--dialog"><section class="t2-dialog t2hs" role="dialog" aria-modal="true" aria-label="Lịch sử thay đổi">
    <div class="t2cl-head"><div><h2>Lịch sử thay đổi</h2><p>${esc(name)}</p></div><button type="button" class="t2lc-close" aria-label="Đóng">${icon('close')}</button></div>
    ${body}</section></div>`;
}
```

### Ghép trong `app/main.js` (`PCC_STATES`, `PCC_SHEETS`, `WEB_LC`, `pccArea`, nhánh checklist / history)

```js
const PCC_STATES = {
  ready: ['sp1'], 'ready-no-image': ['sp8'], incomplete: ['sp3'], 'no-unit': ['sp5'], inactive: ['sp6'],
  loading: ['sp1', { loading: true }], 'loading-deeplink': ['sp1', { loading: true, noTitle: true }],
  error: ['sp1', { error: 'Sản phẩm không tồn tại hoặc đã bị xoá.' }],
  'danger-open': ['sp1', { dangerOpen: true, scrollEnd: true }], 'danger-open-inactive': ['sp6', { dangerOpen: true, scrollEnd: true }],
  'toast-status': ['sp6', {}, ['success', 'Đã cập nhật trạng thái kinh doanh của sản phẩm.']],
  'toast-created': ['sp1', {}, ['success', 'Sản phẩm đã được khởi tạo!']],
};
const STOCK_WARN = ['Sản phẩm vẫn còn tồn kho hiện hành.'];
const PCC_SHEETS = {
  deactivate: ['sp1', 'Ngừng kinh doanh sản phẩm này?', () => deactivateSheet()],
  'deactivate-warning': ['sp1', 'Ngừng kinh doanh sản phẩm này?', () => deactivateSheet(STOCK_WARN)],
  reactivate: ['sp6', 'Kinh doanh lại sản phẩm này?', () => reactivateSheet()],
  'delete-checking': ['sp1', 'Xoá sản phẩm này?', () => loadingRow('Đang kiểm tra điều kiện...')],
  delete: ['sp3', 'Xoá sản phẩm này?', () => deleteSheet()],
  'delete-warning': ['sp1', 'Xoá sản phẩm này?', () => deleteSheet(STOCK_WARN)],
  'delete-blocked': ['sp1', 'Xoá sản phẩm này?', () => deleteBlockedSheet(PCC.sp1.name, ['Sản phẩm đang có trong đơn hàng chưa hoàn tất.'])],
  deleting: ['sp1', 'Xoá sản phẩm này?', () => loadingRow('Đang xóa...')],
};

/** Hộp thoại vòng đời trên web (pcc-web.js lifecycleDialog): [icon, tone, câu, phần thêm, nút chính | null, chỉ "Đóng", đang tải]. */
const issueList = (items) => items.map((m) => `<span class="t2-issue">${icon('error')}<span>${m}</span></span>`).join('');
const WEB_LC = {
  deactivate: (p) => ({ ic: 'ban', text: LC_TEXT.deactivate, primary: ['Ngừng kinh doanh', true] }),
  'deactivate-warning': (p) => ({ ic: 'ban', text: LC_TEXT.deactivate, extra: warnList('Cần xác nhận', STOCK_WARN), primary: ['Ngừng kinh doanh', true] }),
  reactivate: (p) => ({ ic: 'play', text: LC_TEXT.reactivate, primary: ['Kinh doanh lại', true] }),
  'delete-checking': (p) => ({ ic: 'trash', loading: 'Đang kiểm tra điều kiện...', cancelable: true }),
  delete: (p) => ({ ic: 'trash', text: LC_TEXT.delete, primary: ['Xoá sản phẩm', true] }),
  'delete-warning': (p) => ({ ic: 'trash', text: LC_TEXT.delete, extra: warnList('Lưu ý', STOCK_WARN), primary: ['Xoá sản phẩm', true] }),
  'delete-blocked': (p) => ({ ic: 'trash', text: LC_TEXT.blocked(p.name), extra: issueList(['Sản phẩm đang có trong đơn hàng chưa hoàn tất.']), closeOnly: true }),
  deleting: (p) => ({ ic: 'trash', loading: 'Đang xóa...' }),
};

function pccArea(v, sheet) {
  const lv = listState('loaded');
  if (v.screen === 'pcc-sheet' && v.state === 'toast-deleted') {
    return productArea(v, lv, { toastHtml: toast('success', 'Xóa sản phẩm', 'Sản phẩm đã được xóa thành công.') });
  }
  let id; let opts = {}; let t = null; let sh = '';
  if (v.screen === 'pcc') [id, opts = {}, t = null] = PCC_STATES[v.state];
  else {
    const [sid, title, make] = PCC_SHEETS[v.state];
    id = sid;
    // Web ≥ 1024: hộp thoại vòng đời mới (có thẻ sản phẩm); hẹp: sheet như Flutter.
    // T2-F2 (2026-12-07): web từ 840 (isWideLayout) như khu Sản phẩm — trước đây 1024.
    sh = v.width >= WIDE ? lifecycleDialog({ title, p: PCC[sid], ...WEB_LC[v.state](PCC[sid]) }) : sheet(withProduct(make(PCC[sid]), PCC[sid]), { title });
  }
  const o = { p: PCC[id], ...opts };
  return productArea(v, { ...lv, selectedId: id }, {
    sheet: sh,
    toastHtml: t ? toast(t[0], 'Thành công', t[1]) : '',
    detail: (w, split) => pccPage(o, v, w, split),
    webDetail: (t) => pccPane(o, t),
  });
}
// …
    ({ page, overlay } = pccArea(v, sheet));
  } else if (v.screen === 'checklist' && v.width >= WIDE) {
    // Web (chốt Live 2026-11-30): checklist là hộp thoại trên khu Sản phẩm (bảng + ngăn chi tiết của sản phẩm đó), không rời trang.
    const p = v.state === 'empty' ? PCC.sp1 : v.state === 'no-unit-toast' ? PCC.sp5 : { ...PCC.sp3, images: 0 };
    const b = v.state === 'empty' ? [] : evaluate(p).blockers;
    ({ page } = productArea(v, { ...listState('loaded'), selectedId: p.id }, { webDetail: (t) => pccPane({ p }, t), detail: () => '' }));
    const t = v.state === 'no-unit-toast' ? toast('warning', 'Yêu cầu', 'Vui lòng thiết lập đơn vị cơ sở trước.', { bottom: 24, left: v.width - 460, width: 460 }) : '';
    overlay = `${checklistDialog(p, b)}${t}`;
    return renderShell({ device: v.device, width: v.width, height: v.height, location: `/products/items/${p.id}`, orgName: 'Mosaic Retail Demo', overlay }, page);
  } else if (v.screen === 'checklist') {
    const b = v.state === 'empty' ? [] : evaluate(v.state === 'no-unit-toast' ? PCC.sp5 : { ...PCC.sp3, images: 0 }).blockers;
    page = checklistPage(b, v, v.state === 'no-unit-toast' ? 'Vui lòng thiết lập đơn vị cơ sở trước.' : '');
  } else if (v.screen === 'history' && v.width >= WIDE) {
    // Web (chốt Live 2026-11-30): lịch sử là hộp thoại bảng 880 trên khu Sản phẩm (bảng + ngăn chi tiết sp1 ở sau).
    const p = PCC.sp1;
    ({ page } = productArea(v, { ...listState('loaded'), selectedId: p.id }, { webDetail: (t) => pccPane({ p }, t), detail: () => '' }));
    return renderShell({ device: v.device, width: v.width, height: v.height, location: `/products/items/${p.id}`, orgName: 'Mosaic Retail Demo', overlay: historyDialog(v.state, p.name) }, page);
  } else if (v.screen === 'history') {
    page = historyPage(v.state, v);
  } else if (v.screen === 'profile' && v.width >= DESKTOP) {
```

### CSS (`styles/t2.css`)

```css
/* 189-194 hộp thoại */
.t2-dialog { position: relative; width: 100%; max-width: 480px; max-height: 85%; display: flex; flex-direction: column; background: var(--c45-v2-surface-default); border-radius: var(--c45-v2-radius-sheet); box-shadow: var(--c45-v2-elevation-e4); }
.t2-dialog__body { min-height: 0; overflow: auto; padding: 24px 16px 16px; }
.t2-dialog__close { position: absolute; top: 8px; right: 8px; }
.t2-dialog__head { flex: 0 0 auto; display: flex; align-items: center; padding: 8px 8px 8px 16px; }
.t2-dialog__head h2 { flex: 1; min-width: 0; margin: 0; font-size: var(--sh-fs-h3); line-height: 26px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t2-dialog__scroll { min-height: 0; overflow: auto; }
/* 346-414 PCC / sheet / lịch sử (khuôn cũ còn dùng: .t2-readybanner, .t2-sheettext, .t2-sheetwarn, .t2-loadrow, .t2-issue, .t2-centertext, .t2-histstate) */
/* ================================================ SP-04 PCC (đợt 2) */
.t2-split__detail { position: relative; }
.t2-pccbadge { display: flex; align-items: center; padding-right: 12px; }
.t2-pccbadge .t2-badge { align-self: center; }
.t2-badge--danger { background: var(--c45-v2-surface-danger); color: var(--c45-v2-text-danger); }
.t2-pccscroll { flex: 1; min-height: 0; overflow-y: auto; display: flex; flex-direction: column; padding: var(--c45-v2-space-4); }
.t2-pad32 { display: grid; place-items: center; padding: 32px; }
.t2-centertext { margin: 0; padding: 0 var(--c45-v2-space-4); text-align: center; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t2-sum { display: flex; align-items: center; gap: 16px; }
.t2-thumb64 { display: grid; place-items: center; flex: 0 0 64px; width: 64px; height: 64px; border-radius: var(--c45-v2-radius-input); object-fit: cover; }
.t2-thumb64--empty { border-radius: var(--c45-v2-radius-icon-box); background: var(--c45-v2-surface-canvas); color: var(--c45-v2-text-muted); font-size: 32px; }
.t2-sum__text { flex: 1; min-width: 0; display: flex; flex-direction: column; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 500; color: var(--c45-v2-text-primary); }
.t2-sum__name { display: -webkit-box; -webkit-line-clamp: 2; -webkit-box-orient: vertical; overflow: hidden; }
.t2-sum__text small { font-size: var(--sh-fs-sm); line-height: 20px; color: var(--c45-v2-text-secondary); }
.t2-readybanner { display: flex; align-items: center; gap: 8px; padding: 16px; border: 1px solid rgb(147 90 10 / .3); border-radius: var(--c45-v2-radius-card); background: var(--c45-v2-surface-warning); color: var(--c45-v2-text-warning); font-size: 24px; cursor: pointer; }
.t2-readybanner > span { display: flex; flex-direction: column; }
.t2-readybanner b { font-size: var(--sh-fs-md); line-height: 22px; font-weight: 700; }
.t2-readybanner span span { font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; }
.t2-sec { display: flex; align-items: center; gap: 16px; }
.t2-sec .t2-btn { margin-left: -8px; }
.t2-sec__text { flex: 1; min-width: 0; display: flex; flex-direction: column; }
.t2-sec__text b { font-size: var(--sh-fs-md); line-height: 22px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t2-sec__text span { font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t2-sec__text em { font-style: normal; font-size: var(--sh-fs-xs); line-height: 18px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t2-secemoji { display: grid; place-items: center; flex: 0 0 40px; width: 40px; height: 40px; border-radius: var(--c45-v2-radius-icon-box); background: var(--c45-v2-surface-brand); font-size: 20px; }
.t2-secemoji.is-error { background: var(--c45-v2-surface-danger); }
.t2-ibox--dangerline { background: var(--c45-v2-surface-default); color: var(--c45-v2-text-danger); }
.t2-danger { display: flex; flex-direction: column; }
.t2-danger__head { display: flex; align-items: center; gap: 16px; width: 100%; padding: 16px; border: 1px solid rgb(181 50 50 / .3); border-radius: var(--c45-v2-radius-card); background: var(--c45-v2-surface-danger); color: var(--c45-v2-text-danger); text-align: left; font-size: 24px; cursor: pointer; }
.t2-danger.is-open .t2-danger__head { border-radius: 12px 12px 0 0; }
.t2-danger__head > span:not(.t2-ibox) { flex: 1; min-width: 0; display: flex; flex-direction: column; }
.t2-danger__head b { font-size: var(--sh-fs-md); line-height: 22px; font-weight: 700; }
.t2-danger__head span span { font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; }
.t2-danger__body { display: flex; flex-direction: column; border: 1px solid rgb(181 50 50 / .3); border-top: 0; border-radius: 0 0 12px 12px; background: var(--c45-v2-surface-default); }
.t2-danger__item { display: flex; align-items: center; gap: 16px; padding: 16px; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 500; color: var(--c45-v2-text-danger); cursor: pointer; }
.t2-danger__item .icon { font-size: 20px; }
.t2-danger__div { display: block; height: 1px; margin: 0 16px; background: rgb(181 50 50 / .1); }
/* sheet vòng đời / xoá / khôi phục: đệm 20 */
.t2-lc { display: flex; flex-direction: column; padding: 20px; }
.t2-sheettext { margin: 0; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t2-sheetwarn { display: flex; flex-direction: column; padding: 12px; border: 1px solid rgb(147 90 10 / .3); border-radius: var(--c45-v2-radius-input); background: var(--c45-v2-surface-warning); color: var(--c45-v2-text-warning); }
.t2-sheetwarn__head { display: flex; align-items: center; gap: 8px; font-size: 20px; }
.t2-sheetwarn__head b, .t2-sheetwarn__title { font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 700; }
.t2-sheetwarn__row { display: flex; padding-bottom: 4px; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; }
.t2-sheetwarn__row i { font-style: normal; }
.t2-sheeterr { margin: 0; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 600; color: var(--c45-v2-text-danger); }
.t2-loadrow { display: inline-flex; align-items: center; gap: 16px; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 500; color: var(--c45-v2-text-primary); }
.t2-issue { display: flex; align-items: flex-start; gap: 8px; padding: 4px 0; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-danger); }
.t2-issue .icon { flex: 0 0 auto; margin-top: 2px; font-size: 16px; }
/* SP-21 */
.t2-checklist { flex: 1; min-height: 0; overflow-y: auto; display: flex; flex-direction: column; padding: 16px; }
.t2-blocker { display: flex; align-items: center; gap: 12px; padding: 16px; border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-input); background: var(--c45-v2-surface-default); color: var(--c45-v2-text-warning); font-size: 20px; cursor: pointer; }
.t2-blocker > span { flex: 1; min-width: 0; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 500; color: var(--c45-v2-text-primary); }
.t2-ctabtn { min-height: 40px; padding: 0 12px; border: 0; border-radius: 20px; background: transparent; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 600; color: var(--c45-v2-action-primary-default); cursor: pointer; }
/* SP-22 */
.t2-histlist { flex: 1; min-height: 0; overflow-y: auto; display: flex; flex-direction: column; padding: 16px; }
.t2-hist { display: flex; flex-direction: column; margin-bottom: 12px; padding: 16px; border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-card); background: var(--c45-v2-surface-default); }
.t2-hist__head { display: flex; align-items: flex-start; gap: 8px; }
.t2-hist__head b { flex: 1; min-width: 0; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t2-hist__head span { font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t2-hist__row { display: flex; align-items: flex-start; gap: 8px; }
.t2-hist__row span { flex: 0 0 92px; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t2-hist__row b { flex: 1; min-width: 0; text-align: right; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 500; color: var(--c45-v2-text-primary); }
.t2-hist__val { margin: 0; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t2-hist small { font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t2-histstate { display: flex; flex-direction: column; align-items: center; font-size: 48px; color: var(--c45-v2-text-danger); }
.t2-histstate.is-empty { color: var(--c45-v2-text-muted); }
.t2-histstate p { margin: 0; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t2-pad16c { display: grid; place-items: center; padding: 16px; }
/* 737-858 ngăn chi tiết web, hộp vòng đời, Nâng cao web, checklist web, lịch sử web */
.t2d-pane { position: relative; flex: 0 0 var(--t2d-w); width: var(--t2d-w); min-height: 0; display: flex; flex-direction: column; border-left: 1px solid var(--c45-v2-border-default); background: var(--c45-v2-surface-canvas); }
.t2d-pane button { font-family: inherit; }
.t2d-pane :focus-visible { outline: 2px solid var(--c45-v2-focus-ring); outline-offset: 2px; }
.t2d-head { flex: 0 0 auto; display: flex; align-items: flex-start; gap: 16px; min-height: 97px; padding: 20px 16px 20px 24px; background: var(--c45-v2-surface-default); border-bottom: 1px solid var(--c45-v2-border-default); }
.t2d-thumb { display: grid; place-items: center; flex: 0 0 56px; width: 56px; height: 56px; border-radius: var(--c45-v2-radius-input); object-fit: cover; }
.t2d-thumb--empty { background: var(--c45-v2-surface-canvas); color: var(--c45-v2-text-secondary); }
.t2d-thumb--empty svg { width: 40%; height: 40%; }
.t2d-head__t { flex: 1; min-width: 0; display: flex; flex-direction: column; gap: 4px; }
.t2d-head__name { display: flex; align-items: center; gap: 12px; min-width: 0; min-height: 32px; }
.t2d-head__name h1 { margin: 0; min-width: 0; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; font-size: 22px; line-height: 32px; font-weight: 700; letter-spacing: -0.3px; color: var(--c45-v2-text-primary); }
.t2d-head__name h1:empty { display: none; }
.t2d-head__name .t2-badge { align-self: center; }
.t2d-head__t p { display: flex; flex-wrap: wrap; gap: 8px; margin: 0; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 500; color: var(--c45-v2-text-secondary); font-variant-numeric: tabular-nums; }
.t2d-head__t p i { font-style: normal; color: var(--c45-v2-text-muted); }
.t2d-close { flex: 0 0 auto; display: grid; place-items: center; width: 40px; height: 40px; padding: 0; border: 0; border-radius: var(--c45-v2-radius-button); background: transparent; color: var(--c45-v2-text-secondary); font-size: 20px; cursor: pointer; }
.t2d-close:hover { background: var(--c45-v2-neutral-150); color: var(--c45-v2-text-primary); }
.t2d-scroll { flex: 1; min-height: 0; overflow-y: auto; display: flex; flex-direction: column; gap: 16px; padding: 20px 24px 32px; }
.t2d-center { flex: 1; display: grid; place-items: center; padding: 24px; }
.t2d-group { flex: 0 0 auto; border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-card); background: var(--c45-v2-surface-default); overflow: hidden; }
.t2d-group > h2 { margin: 0; padding: 12px 16px; border-bottom: 1px solid var(--c45-v2-border-default); font-size: var(--sh-fs-md); line-height: 20px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t2d-row { display: flex; align-items: center; gap: 12px; min-height: 64px; padding: 10px 8px 10px 16px; }
.t2d-row + .t2d-row { border-top: 1px solid var(--c45-v2-border-default); }
.t2d-row.is-tap { cursor: pointer; transition: background-color .12s ease-out; }
.t2d-row.is-tap:hover { background: var(--c45-v2-neutral-50); }
.t2d-mark { display: grid; place-items: center; flex: 0 0 32px; width: 32px; height: 32px; border-radius: var(--c45-v2-radius-input); background: var(--c45-v2-surface-brand); color: var(--c45-v2-action-primary-default); font-size: 18px; }
.t2d-mark--emoji { font-size: 16px; }
.t2d-mark--emoji.is-error { background: var(--c45-v2-surface-danger); }
.t2d-row__t { flex: 1; min-width: 0; display: flex; flex-direction: column; }
.t2d-row__t b { font-size: var(--sh-fs-md); line-height: 22px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t2d-row__t span, .t2d-row__t em { font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; font-style: normal; color: var(--c45-v2-text-secondary); font-variant-numeric: tabular-nums; overflow-wrap: anywhere; }
.t2d-link { flex: 0 0 auto; height: 36px; margin: 4px 0; padding: 0 12px; border: 0; border-radius: var(--c45-v2-radius-button); background: transparent; font: inherit; font-size: var(--sh-fs-md); line-height: 20px; font-weight: 600; color: var(--c45-v2-text-brand); cursor: pointer; white-space: nowrap; }
.t2d-link:hover:not(:disabled) { background: var(--c45-v2-surface-success); }
.t2d-link:disabled { opacity: var(--c45-v2-opacity-disabled); cursor: default; }
.t2d-pane .t2-toast { left: 24px; right: 24px; }

/* Hộp thoại vòng đời web (pcc-web.js lifecycleDialog, chốt Impeccable Live 2026-11-30) */
.t2lc { max-width: 520px; overflow: hidden; }
.t2lc button { font-family: inherit; }
.t2lc :focus-visible { outline: 2px solid var(--c45-v2-focus-ring); outline-offset: 2px; }
.t2lc-top { display: flex; align-items: flex-start; gap: 16px; padding: 24px 24px 0; }
.t2lc-ic { display: grid; place-items: center; flex: 0 0 40px; width: 40px; height: 40px; border-radius: var(--c45-v2-radius-icon-box); font-size: 20px; }
.t2lc-ic--danger { background: var(--c45-v2-surface-danger); color: var(--c45-v2-text-danger); }
.t2lc-ic--brand { background: var(--c45-v2-surface-brand); color: var(--c45-v2-action-primary-default); }
.t2lc-t { flex: 1; min-width: 0; display: flex; flex-direction: column; gap: 4px; }
.t2lc-t h2 { margin: 0; font-size: var(--sh-fs-h3); line-height: 26px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t2lc-t p { margin: 0; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t2lc-loading { display: flex; align-items: center; gap: 12px; padding-top: 4px; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t2lc-loading .t2-spin { width: 20px; height: 20px; border-width: 2.5px; }
.t2lc-close { flex: 0 0 auto; display: grid; place-items: center; width: 40px; height: 40px; margin: -8px -8px 0 0; padding: 0; border: 0; border-radius: var(--c45-v2-radius-button); background: transparent; color: var(--c45-v2-text-secondary); font-size: 20px; cursor: pointer; }
.t2lc-close:hover { background: var(--c45-v2-neutral-150); color: var(--c45-v2-text-primary); }
.t2lc-prod { display: flex; align-items: center; gap: 12px; margin: 16px 24px 0 80px; padding: 8px 12px 8px 8px; border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-input); background: var(--c45-v2-neutral-50); }
.t2lc-prod .t2d-thumb { flex-basis: 36px; width: 36px; height: 36px; border-radius: 6px; }
.t2lc-prod > span { min-width: 0; display: flex; flex-direction: column; }
.t2lc-prod b { overflow: hidden; text-overflow: ellipsis; white-space: nowrap; font-size: var(--sh-fs-md); line-height: 20px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t2lc-prod small { font-size: var(--sh-fs-xs); line-height: 18px; font-weight: 500; color: var(--c45-v2-text-secondary); font-variant-numeric: tabular-nums; }
.t2lc-extra { display: flex; flex-direction: column; gap: 8px; margin: 12px 24px 0 80px; }
.t2lc-extra > .t2-gap:first-child { display: none; }
.t2lc-extra .t2-sheeterr { margin: 0; }
.t2lc-foot { display: flex; justify-content: flex-end; gap: 12px; padding: 24px; }
.t2lc-foot .t2-btn { height: 40px; }

/* Khối Nâng cao của ngăn chi tiết web (pcc-web.js webDanger, chốt Impeccable Live 2026-11-30): dòng chân 48, không khung */
.t2dz { flex: 0 0 auto; display: flex; flex-direction: column; margin-top: 8px; border-top: 1px solid var(--c45-v2-border-strong); }
.t2dz-head { display: flex; align-items: center; gap: 12px; width: 100%; height: 48px; padding: 0 8px; border: 0; background: transparent; color: var(--c45-v2-text-secondary); font: inherit; font-size: 18px; text-align: left; cursor: pointer; }
.t2dz-head:hover { background: var(--c45-v2-neutral-150); }
.t2dz-head b { font-size: var(--sh-fs-md); line-height: 22px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t2dz-head small { flex: 1; min-width: 0; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t2dz-body { display: flex; flex-direction: column; padding: 0 0 8px; }
.t2dz-item { display: flex; align-items: center; gap: 12px; width: 100%; min-height: 44px; padding: 0 8px 0 16px; border: 0; border-top: 1px solid var(--c45-v2-border-default); background: transparent; font: inherit; font-size: 18px; text-align: left; color: var(--c45-v2-text-danger); cursor: pointer; }
.t2dz-item span { font-size: var(--sh-fs-md); line-height: 22px; font-weight: 500; }
.t2dz-item:hover { background: var(--c45-v2-surface-danger); }
/* Hộp thoại vòng đời đang chờ (chốt Live 2026-11-30): tiêu đề canh giữa hộp icon, thẻ sản phẩm đủ ngang, vòng tải + chữ bên phải thẻ */
.t2lc.is-busy .t2lc-t { justify-content: center; min-height: 40px; }
.t2lc.is-busy .t2lc-prod { margin-left: 24px; }
.t2lc-prod > .t2lc-state { margin-left: auto; display: inline-flex; flex-direction: row; align-items: center; gap: 8px; }
.t2lc-state .t2-spin { width: 18px; height: 18px; border-width: 2.5px; }
.t2lc-state em { font-style: normal; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); white-space: nowrap; }

/* SP-21 checklist web (pcc-web.js checklistDialog, chốt Impeccable Live 2026-11-30): hộp thoại trên khu Sản phẩm */
.t2cl { max-width: 560px; overflow: hidden; }
.t2cl button { font-family: inherit; }
.t2cl :focus-visible { outline: 2px solid var(--c45-v2-focus-ring); outline-offset: 2px; }
.t2cl-head { flex: 0 0 auto; display: flex; align-items: flex-start; gap: 12px; padding: 20px 24px 16px; border-bottom: 1px solid var(--c45-v2-border-default); }
.t2cl-head > div { flex: 1; min-width: 0; }
.t2cl-head h2 { margin: 0; font-size: var(--sh-fs-h3); line-height: 26px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t2cl-head p { margin: 2px 0 0; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t2cl-list { min-height: 0; overflow-y: auto; display: flex; flex-direction: column; padding: 4px 8px 12px; }
.t2cl-row { display: flex; align-items: center; gap: 12px; min-height: 64px; padding: 10px 16px; }
.t2cl-row + .t2cl-row { border-top: 1px solid var(--c45-v2-border-default); }
.t2cl-ic { display: grid; place-items: center; flex: 0 0 32px; width: 32px; height: 32px; border-radius: var(--c45-v2-radius-input); background: var(--c45-v2-surface-warning); color: var(--c45-v2-text-warning); font-size: 18px; }
.t2cl-msg { flex: 1; min-width: 0; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 500; color: var(--c45-v2-text-primary); }
.t2cl-cta { height: 36px; padding: 0 8px 0 12px; gap: 4px; font-size: var(--sh-fs-sm); }
.t2cl-cta svg { font-size: 16px; color: var(--c45-v2-text-secondary); }
.t2cl-empty { margin: 0; padding: 32px 24px; text-align: center; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 500; color: var(--c45-v2-text-secondary); }

/* SP-22 lịch sử web (pcc-web.js historyDialog, chốt Impeccable Live 2026-11-30): hộp thoại bảng 880 */
.t2hs { max-width: 880px; max-height: 85%; overflow: hidden; }
.t2hs button { font-family: inherit; }
.t2hs :focus-visible { outline: 2px solid var(--c45-v2-focus-ring); outline-offset: 2px; }
.t2hs-tr { display: grid; grid-template-columns: 132px 200px minmax(0, 1fr) 88px; column-gap: 16px; align-items: start; padding: 12px 24px; }
.t2hs-tr--head { flex: 0 0 auto; padding-block: 8px; background: var(--c45-v2-neutral-50); border-bottom: 1px solid var(--c45-v2-border-default); }
.t2hs-tr--head span { font-size: var(--sh-fs-xs); line-height: 18px; font-weight: 600; color: var(--c45-v2-text-secondary); }
.t2hs-rows { min-height: 0; overflow-y: auto; }
.t2hs-rows .t2hs-tr + .t2hs-tr { border-top: 1px solid var(--c45-v2-border-default); }
.t2hs-tr time, .t2hs-actor { font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); font-variant-numeric: tabular-nums; }
.t2hs-tr > b { font-size: var(--sh-fs-md); line-height: 20px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t2hs-rows .t2hs-tr > div { display: flex; flex-direction: column; gap: 4px; min-width: 0; }
.t2hs-val { margin: 0; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); overflow-wrap: anywhere; }
.t2hs-kv { display: grid; grid-template-columns: max-content 1fr; gap: 4px 16px; margin: 0; }
.t2hs-kv dt { font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t2hs-kv dd { margin: 0; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 600; color: var(--c45-v2-text-primary); font-variant-numeric: tabular-nums; }
.t2hs-meta { font-size: var(--sh-fs-xs); line-height: 18px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t2hs-none { font-style: normal; color: var(--c45-v2-text-muted); }
.t2hs-more { display: grid; place-items: center; padding: 16px; border-top: 1px solid var(--c45-v2-border-default); }
.t2hs-state { display: flex; flex-direction: column; align-items: center; gap: 16px; padding: 48px 24px; text-align: center; font-size: 48px; }
.t2hs-state p { margin: 0; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t2hs-state.is-error { color: var(--c45-v2-text-danger); }
.t2hs-state.is-empty { color: var(--c45-v2-text-muted); }

/* Màn con dạng biểu mẫu web (pcc-web.js formDialog, chốt Impeccable Live 2026-11-30): hộp thoại 560 */
.t2fd { max-width: 560px; overflow: hidden; }
.t2fd button { font-family: inherit; }
/* 1244-1293 PCC / sheet / checklist / lịch sử iPhone */
.t2pm-scroll { flex: 1; min-height: 0; overflow-y: auto; scrollbar-width: none; padding: var(--c45-v2-space-4) var(--c45-v2-space-4) 32px; }
.t2pm-scroll::-webkit-scrollbar { display: none; }
.t2pm-hero { display: flex; align-items: center; gap: 14px; margin-bottom: var(--c45-v2-space-4); padding: 14px; border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-card); background: var(--c45-v2-surface-default); }
.t2pm-hero img, .t2pm-noimg { flex: 0 0 64px; width: 64px; height: 64px; border-radius: var(--c45-v2-radius-input); object-fit: cover; }
.t2pm-noimg { display: grid; place-items: center; background: var(--c45-v2-surface-canvas); color: var(--c45-v2-text-muted); font-size: 28px; }
.t2pm-hero div { display: flex; flex-direction: column; gap: 2px; min-width: 0; }
.t2pm-hero b { font-size: var(--sh-fs-lg); line-height: 22px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t2pm-hero span { font-size: var(--sh-fs-md); color: var(--c45-v2-text-primary); }
.t2pm-hero small { font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
.t2pm-grp { margin-bottom: var(--c45-v2-space-4); }
.t2pm-grp h2 { margin: 0 4px 8px; font-size: var(--sh-fs-sm); font-weight: 700; color: var(--c45-v2-text-secondary); }
.t2pm-grp ul { margin: 0; padding: 0; list-style: none; border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-card); background: var(--c45-v2-surface-default); overflow: hidden; }
.t2pm-grp li { position: relative; display: flex; align-items: center; gap: 12px; min-height: 52px; padding: 8px 10px 8px var(--c45-v2-space-4); cursor: pointer; }
.t2pm-grp li + li::before { content: ''; position: absolute; top: 0; left: var(--c45-v2-space-4); right: 0; border-top: 1px solid var(--c45-v2-border-default); }
.t2pm-t { flex: 1; min-width: 0; display: flex; flex-direction: column; font-size: var(--sh-fs-md); line-height: 20px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t2pm-t small { margin-top: 2px; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; font-size: var(--sh-fs-xs); line-height: 17px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t2pm-v { flex: 0 0 auto; max-width: 50%; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; font-size: var(--sh-fs-md); font-weight: 500; color: var(--c45-v2-text-secondary); font-variant-numeric: tabular-nums; }
.t2pm-v.is-miss { color: var(--c45-v2-text-danger); font-weight: 600; }
.t2pm-chev { display: grid; font-size: 18px; color: var(--c45-v2-text-muted); }
.t2pm-grp li.is-lock { cursor: default; padding-right: var(--c45-v2-space-4); }
.t2pm-grp li.is-lock .t2pm-t { color: var(--c45-v2-text-muted); }
.t2pm-adv { margin-top: 8px; border: 1px dashed var(--c45-v2-border-strong); border-radius: var(--c45-v2-radius-card); }
.t2pm-adv__head { display: flex; align-items: center; gap: 12px; width: 100%; min-height: 52px; padding: 8px 14px 8px var(--c45-v2-space-4); border: 0; background: transparent; font: inherit; text-align: left; cursor: pointer; }
.t2pm-adv__head span { flex: 1; display: flex; flex-direction: column; }
.t2pm-adv__head b { font-size: var(--sh-fs-md); font-weight: 600; color: var(--c45-v2-text-secondary); }
.t2pm-adv__head small { font-size: var(--sh-fs-xs); color: var(--c45-v2-text-muted); }
.t2pm-adv__head svg { font-size: 20px; color: var(--c45-v2-text-muted); }
.t2pm-adv.is-open { border-style: solid; border-color: var(--c45-v2-border-default); background: var(--c45-v2-surface-default); }
.t2pm-adv__body { display: flex; flex-direction: column; border-top: 1px solid var(--c45-v2-border-default); }
.t2pm-advitem { display: flex; align-items: center; gap: 12px; min-height: 48px; padding: 0 var(--c45-v2-space-4); border: 0; background: transparent; font: inherit; font-size: var(--sh-fs-md); font-weight: 600; color: var(--c45-v2-text-danger); cursor: pointer; }
.t2pm-advitem + .t2pm-advitem { border-top: 1px solid var(--c45-v2-border-default); }
.t2pm-advitem svg { font-size: 20px; }
.t2pm-advitem.is-safe { color: var(--c45-v2-text-brand); }
/* Sheet vòng đời iPhone (chốt Live 2026-12-03) */
.t2-lcprod { display: flex; align-items: center; gap: 12px; margin-bottom: var(--c45-v2-space-4); padding: 12px; border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-card); background: var(--c45-v2-surface-canvas); }
.t2-lcprod img, .t2-lcprod__noimg { flex: 0 0 44px; width: 44px; height: 44px; border-radius: var(--c45-v2-radius-input); object-fit: cover; }
.t2-lcprod__noimg { display: grid; place-items: center; background: var(--c45-v2-surface-default); color: var(--c45-v2-text-muted); font-size: 20px; }
.t2-lcprod span { display: flex; flex-direction: column; min-width: 0; }
.t2-lcprod b { overflow: hidden; text-overflow: ellipsis; white-space: nowrap; font-size: var(--sh-fs-md); font-weight: 700; color: var(--c45-v2-text-primary); }
.t2-lcprod small { font-size: var(--sh-fs-xs); color: var(--c45-v2-text-secondary); }
.t2-lcbtns { display: flex; flex-direction: column; gap: var(--c45-v2-space-2); }
/* SP-21 checklist iPhone (chốt Live 2026-12-03: danh sách đánh số) */
.t2ck { flex: 1; min-height: 0; overflow-y: auto; padding: var(--c45-v2-space-4) var(--c45-v2-space-4) 32px; }
.t2ck-head { margin: 0 4px 10px; font-size: var(--sh-fs-md); font-weight: 700; color: var(--c45-v2-text-warning); }
.t2ck-list { margin: 0; padding: 0; list-style: none; border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-card); background: var(--c45-v2-surface-default); }
.t2ck-list li { display: flex; align-items: center; gap: 12px; min-height: 56px; padding: 8px 6px 8px 14px; }
.t2ck-list li + li { border-top: 1px solid var(--c45-v2-border-default); }
.t2ck-n { display: grid; place-items: center; flex: 0 0 24px; width: 24px; height: 24px; border-radius: var(--c45-v2-radius-pill); background: var(--c45-v2-surface-warning); font-style: normal; font-size: var(--sh-fs-xs); font-weight: 700; color: var(--c45-v2-text-warning); }
.t2ck-list b { flex: 1; min-width: 0; font-size: var(--sh-fs-md); font-weight: 600; color: var(--c45-v2-text-primary); }
.t2ck-list button { display: inline-flex; align-items: center; gap: 2px; height: 44px; padding: 0 6px; border: 0; background: none; font: inherit; font-size: var(--sh-fs-sm); font-weight: 600; color: var(--c45-v2-text-brand); white-space: nowrap; cursor: pointer; }
/* 1546-1549 thử lại + khung xương */
.t2-retry { display: flex; flex-direction: column; align-items: center; gap: 16px; padding: 0 24px; text-align: center; }
/* PCC đang tải (TH-02 P-01, 2026-12-06): khối thẻ trắng có viền, vạch xám bên trong — nhìn ra trên nền canvas. */
.t2-skelcard { display: flex; flex-direction: column; gap: 14px; padding: 16px; border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-card); background: var(--c45-v2-surface-default); }
.t2-skelcard .t2-skel { background: var(--c45-v2-border-default); }
```

### Token CSS → Flutter (thêm vào bảng của T2-F1)

| CSS | Flutter |
|---|---|
| `surface-warning` / `text-warning`; viền `rgb(147 90 10 / .3)` | `colors.warningBg` / `colors.warning`; `colors.warning.withValues(alpha: .3)` |
| `surface-danger` / `text-danger`; viền `rgb(181 50 50 / .3)`, gạch `/ .1` | `colors.dangerBg` / `colors.danger`; `colors.danger.withValues(alpha: .3 / .1)` |
| `radius-sheet` 16, `radius-icon-box`, `radius-button` | `VRadius.r16`, `VRadius.iconBox` (nếu không có: `VRadius.r8`, ghi lệch), `VRadius.button` |
| `elevation-e4` | `VShadows.e4` |
| `focus-ring` | viền focus mặc định của `InkWell` / `FocusableActionDetector` (`colors.focusRing` nếu có) |
| chữ 22 / 32 w700 ls −0.3 (tên ngăn) | `VTypography.headingH2.copyWith(height: 32/22, letterSpacing: -0.3)` |
| `fs-lg` 16 (tên thẻ đầu iPhone) | `VTypography.bodyDefault.copyWith(fontSize: 16, height: 22/16, fontWeight: w700)` `// t2.css:1250` |
| `.t2-spin` 18 / 20, `--material` 36 | `SizedBox(18|20, CircularProgressIndicator(strokeWidth: 2.5))`; 36 mặc định |
| `rgba(14,17,22,.08)` (không dùng ở F2) | — |

Icon: `clipboard`, `camera`, `ruler`→`straighten`, `fileText`→`description`, `coins`, `tag`, `inventory`, `history`, `ban`, `play`, `trash`→`delete`, `chevronUp` / `chevronDown`, `close`, `image`, `error`, `alert`→`warning`, `chevronRight`, `arrowLeft`→`arrowBack`, `check`.

### Ánh xạ phần tử → Flutter

| Prototype | Flutter |
|---|---|
| `.t2d-pane` | `ProductDetailPane` nền `background`; ngăn 560 do `ProductAreaWide` (F1) đặt |
| `.t2d-head` | `Container` min cao 97, đệm 20/16/20/24, nền `surface`, gạch dưới; `Row(start)`: `ProductThumb(size 56)` · khe 16 · cột khe 4 [`Row` tên + khe 12 + `VBadge(isSmall)`, `Wrap` khe 8 "Giá niêm yết: …" · "·" `textMuted` · "Tồn (…): …" `bodyDefault` w500 `textSecondary` tabular] · `VIconButton(close, 40)` |
| `.t2d-group` | `_PaneGroup(title?, rows)`: viền `borderDefault` bo 12 nền `surface` `ClipRRect`; tiêu đề đệm 12/16 `bodyDefault` w600 h 20 + gạch dưới |
| `.t2d-row` | `_PaneRow`: `InkWell` min cao 64, đệm 10/8/10/16, khe 12; ô dấu 32 bo 8 nền `surfaceBrand` icon 18 `primary` (emoji 16; lỗi nền `dangerBg`); cột tiêu đề `bodyDefault` w600 + phụ `bodySmall` w500 `textSecondary` (+ "Thiếu thông tin bắt buộc"); nút chữ `.t2d-link` cao 36 đệm 12 `bodyDefault` w600 `textBrand`, hover `successBg`, tắt `VOpacity.disabled`; gạch giữa dòng |
| `.t2dz` | `_PaneDangerZone` (Q16) |
| `.t2-readybanner` | `ProductReadinessBanner(count, onTap)`: đệm 16, nền `warningBg`, viền `warning` α .3, bo 12, icon `error` 24 + khe 8 + ["Cần bổ sung (N)" `bodyDefault` w700, khe 4, "Bấm để xem checklist và bổ sung từng mục." `bodySmall` w500], chữ `warning`; `Semantics(button)` |
| `.t2pm-hero` | `_NarrowHero`: viền bo 12 nền `surface` đệm 14 khe 14, lề dưới 16; ảnh 64 bo 8 (trống: nền `background` icon `image` 28 `textMuted`); cột khe 2 [tên 16 w700, "Giá niêm yết: …" `bodyDefault` `textPrimary`, "Tồn (…): …" `bodySmall` `textSecondary`] |
| `.t2pm-grp` | `_NarrowGroup(title?, rows)`: tiêu đề lề 0/4/8 `bodySmall` w700 `textSecondary`; khối viền bo 12 nền `surface`; dòng min 52 đệm 8/10/8/16 khe 12, gạch thụt 16; giá trị `bodyDefault` w500 `textSecondary` tabular (`miss` → `danger` w600), `›` 18 `textMuted`; lề dưới 16 |
| `.t2pm-adv` | `_NarrowAdvanced` (Q16) |
| `.t2lc` | `ProductLifecycleDialog`: `Dialog` maxWidth 520 bo 16 bóng e4; trên đệm 24/24/0: hộp icon 40 (`dangerBg` / `danger`), khe 16, [tiêu đề `headingH3` w700 h 26, câu `bodyDefault` w500 `textSecondary`], × 40 lề −8; thẻ sản phẩm lề 16/24/0/80 (đang chờ: lề trái 24) đệm 8/12/8/8 viền bo 8 nền `neutral50`: ảnh 36 bo 6 · tên `bodyDefault` w600 + SKU `caption` · [vòng 18 + chữ `bodySmall` khi chờ]; phần thêm lề 12/24/0/80 khe 8; chân đệm 24 canh phải khe 12, nút cao 40 "Huỷ" (secondary) + nút chính (danger) |
| `.t2-lc` + `.t2-lcprod` + `.t2-lcbtns` | `ProductLifecycleSheet`: đệm 20; thẻ sản phẩm đệm 12 viền bo 12 nền `background` ảnh 44 bo 8 + [tên `bodyDefault` w700 1 dòng, phụ `caption` `textSecondary`], lề dưới 16; câu `bodyDefault` w500 `textSecondary`; [`_WarnBox`]; khe 24; 2 nút đủ ngang khe 8: nút chính (danger) trên, "Huỷ" (secondary) dưới |
| `.t2-sheetwarn` | `_WarnBox(title, items)`: đệm 12 nền `warningBg` viền `warning` α .3 bo 8; icon `warning` 20 + khe 8 + tiêu đề `bodySmall` w700; khe 8; "• " + câu `bodySmall` w500 đệm dưới 4; chữ `warning` |
| `.t2-issue` | icon `error` 16 + khe 8 + `bodySmall` w500 `danger`, đệm dọc 4 |
| `.t2cl-*` (web) / `.t2ck-*` (iPhone) | `ProductReadinessChecklistView(compact)`: web — dòng min 64 đệm 10/16 khe 12: ô 32 bo 8 `warningBg` icon `error` 18 `warning` · câu `bodyDefault` w500 · `VButton.secondary` cao 36 "<CTA>" + `chevronRight` 16; iPhone — "Cần bổ sung (N)" `bodyDefault` w700 `warning` lề 0/4/10; khối viền bo 12; dòng min 56 đệm 8/6/8/14: số trong vòng 24 `warningBg` `caption` w700 `warning` · câu w600 · nút chữ `bodySmall` w600 `textBrand` cao 44 + `chevronRight` 16; khối "Nên bổ sung" (Q8) cùng khuôn, ô số thay icon `image` |
| `.t2hs-*` (web) / `.t2ht-*` (iPhone) | `ProductChangeHistoryView(compact)` (Q25) |
| `.t2-skelcard` | `_SkelCard(widthFactors)`: viền bo 12 nền `surface` đệm 16; `FractionallySizedBox(widthFactor)` + `VSkeleton(height 14, radius 4)` khe 14 |

## Bảng "Đang làm gì"

| Thứ bị thay / xoá | Đang làm gì | Sau khi sửa nằm ở đâu | Test giữ hành vi |
|---|---|---|---|
| `ProductControlCenterPage` (`VPageScaffold`, ← / ×, nhãn) | Tạo cubit + `loadControlCenter`; giữ `_product` (từ `extra` hoặc tối thiểu); cập nhật `_product` khi tải xong; tiêu đề = tên; nhãn 3 giá trị; toast vòng đời thành công / lỗi; cảnh báo → mở lại sheet có "Cần xác nhận"; chặn mở 2 sheet (`_isBottomSheetOpen`) | Trang giữ cubit + listener; dựng `ProductDetailPane` / `ProductControlCenterNarrow` theo `isWideLayout`; nhãn Q6; chặn mở trùng giữ | có sẵn `pcc_on_mutated_after_reload`, `PCC instantiated by productId alone…`; T0 `t0_warning_reopens_sheet_with_ack`, `t0_double_tap_opens_one_sheet` |
| `ProductControlCenterBody` | Lỗi: chữ xám giữa; tải: vòng; thẻ tóm tắt, banner (đếm cả ảnh), 10 thẻ, danger; mở màn con bằng `push` + `await` → `_reload` (tải PCC + `onMutated`); checklist tải lại PCC + readiness trước khi mở; đã xoá → "Sửa" mờ | Pane / Narrow; tải lại bằng `ProductSubrouteReturnListener` (Q5); checklist giữ tải trước; tải lại giữ nội dung (Q14); đã xoá → P-07 (Q15) | có sẵn `t93_sp04_banner_by_readiness` (sửa ca chỉ thiếu ảnh — Q7), `w8_note_from_url_keeps_profile_fields`, `pcc_stock_card_view_only`; T0 `t0_return_from_subscreen_reloads`; Task 3 `reload_keeps_content` |
| `ProductControlCenterSectionCard` trong test | `catalog_e2e_harness.dart` (dòng 16, 335–429: mở Hồ sơ / Ảnh / Tồn kho / Giá cơ sở / Khung giá / nhóm) và `product_manual_base_price_e2e_test.dart:137` tìm thẻ theo kiểu widget | Tìm theo chữ dòng (`find.text(<tiêu đề>)`, chạm dòng) — Task 3 | 16 file test dùng harness + `product_manual_base_price_e2e_test` |
| `presentation.dart` export `product_readiness_checklist_body.dart` (dòng 43) | Barrel của feature | Bỏ dòng export — Task 4 | `dart analyze lib test` |
| `ProductControlCenterStatusBadge` | "Đã xóa" / "Sẵn sàng bán" / "Thiếu dữ liệu"; lúc tải → "Thiếu dữ liệu" đỏ | `productStatusBadge` (Q6) — **đổi có chủ đích** | có sẵn `ready PCC shows success badge…`; Task 2 `badge_*` |
| `product_lifecycle_bottom_sheets.dart` | `showVAdaptiveSheet` (≥ 1024 hộp thoại); câu + [Cần xác nhận] + "Huỷ" \| nút chính ngang; bấm chính → `pop` rồi `onAction` | `showProductLifecycleConfirm` (Q17) — 840 thay 1024, 2 nút dọc iPhone (**đổi có chủ đích**) | T0 `t0_deactivate_confirm_calls_rpc_once` |
| `ProductDeleteConfirmDialog` | `checkEligibility` khi mở; kiểm tra / xoá: vòng + chữ; cảnh báo → "Lưu ý", bấm xoá gửi `confirmAcknowledgeWarnings: hasWarnings`; blocker → chỉ "Đóng"; thành công: toast, đóng sheet, split → `onDeleted` + `go`, hẹp → `pop(true)`; lỗi: toast + đóng | Giữ luồng; rẽ `isWideLayout` (Q17, Q19); gửi `expectedVersion` (Q21) | có sẵn `product_soft_delete_e2e_test.dart` (W5, `split_delete_clears_detail` → `area_delete_clears_pane` F1) |
| `ProductRestoreConfirmDialog` + restore | Khôi phục sản phẩm đã xoá | Bỏ (Q20) | — (xoá ca restore) |
| Route `/checklist`, `/change-history` top-level | Trang toàn màn ngoài khung; thiếu `extra` → về PCC | Route con ở navigator gốc, `ProductSubroutePage` (Q2, Q4); `redirect` giữ | có sẵn `b2_*`, `renders history items…`; Task 1 `subroute_*` |
| `ProductReadinessChecklistBody` | Chỉ liệt kê blocker (cả ảnh), ô bo 8, CTA `TextButton` | `ProductReadinessChecklistView` (Q8) | có sẵn `b2_${code}_navigates`, `b2_requires_base_unit_first`, `g7_*` |
| `ProductChangeHistoryPage` + item | Vòng đầu; lỗi chưa có dòng: icon + câu + "Thử lại"; rỗng; `RefreshIndicator`; cuộn 90 % tải thêm; thẻ khung giá / thẻ thường | `ProductChangeHistoryView` (Q25); `RefreshIndicator` giữ ở iPhone; Q26 | có sẵn 3 ca trang + 4 ca item (đổi sang widget mới, giữ điều kiện) |
| `ProductChangeHistoryCubit` | Tải trang 20; `hasReachedMax = items < 20`; lỗi → `failure` | Q26 | có sẵn 2 ca; Task 4 thêm |
| `ProductSoftDeleteCubit` lỗi | `catch (_)` → câu cố định | Q22 | Task 2 `delete_stale_version_message` |

## Review Focus

0. **PCC mở ở `/view`** (trợ lý AI, màn tạo khi trùng mã): mở checklist / lịch sử không dựng thêm StoreShell, quay về tải lại đúng 1 lần. Test Task 1, Task 3.
1. **Mở lịch sử ở 1280 rồi kéo cửa sổ về 700** (và ngược lại): cùng route, State giữ (dòng đã tải còn, không tải lại từ đầu), đổi hộp thoại ↔ toàn màn. Test Task 1 `subroute_resize_keeps_state`.
2. **Back trình duyệt** (= `router.go('/products/items/p1')`) từ `/checklist` hoặc từ màn con top-level (`/profile-maintenance`): hộp đóng, PCC gọi `getControlCenter` **đúng 1 lần**; từ `/change-history` không tải lại. Test Task 3.
3. **Sau khi xoá, Back về `/products/items/p1`**: P-07 "Sản phẩm không tồn tại hoặc đã bị xoá.", không có dòng sửa / Nâng cao. Test Task 3 `deleted_product_by_url_shows_error`.
4. **Cửa sổ 900 × 800**: bấm "Ngừng kinh doanh" → hộp thoại 520 (không phải sheet đáy) trên ngăn đè; chạm nền mờ của hộp không làm đóng ngăn. Test Task 5 `lifecycle_dialog_at_900`.
5. **Cuộn nhanh lịch sử 45 mục** (3 trang): không lời gọi trùng `offset`, không dòng lặp; trang 3 lỗi → còn 40 dòng + toast một lần. Test Task 4.
6. **Tải lại không nhấp nháy** (Q14): mở rồi đóng checklist, ngừng KD xong — ngăn không thành khung xương, nhãn không mất, vị trí cuộn giữ; tải lại lỗi → toast, nội dung còn. Test Task 3 `reload_keeps_content`, `reload_failure_keeps_content`.
7. **Harness cũ** (`catalog_e2e_harness.dart`, route top-level không có `ProductSubroutePage`): checklist / lịch sử vẫn dựng toàn màn, không lỗi scope. Test Task 1 `subroute_page_without_scope_is_full_page` + các e2e dùng harness.

---

### Task 0: Test giữ hành vi trên code sau T2-F1

**Files:**
- Create: `apps/erp/test/features/catalog/presentation/t2f2_behavior_preservation_test.dart`

**Interfaces:**
- Consumes: `support/catalog_router_harness.dart` (`appRouter` thật), `support/fake_catalog_backend.dart`, `support/recording_catalog_repositories.dart`. Chỉ tìm theo chữ / `Key` có sẵn và `find.byTooltip` — không theo kiểu widget sẽ xoá.

- [ ] **Step 1: Viết ca** (390 × 844, sản phẩm `p1` đủ dữ liệu, `p3` thiếu giá + khung giá):

```dart
testWidgets('t0_return_from_subscreen_reloads', …)        // mở PCC p1; push '/products/items/p1/profile-maintenance' (extra model); pop → getControlCenter('p1') thêm ≥ 1 lần
testWidgets('t0_deactivate_confirm_calls_rpc_once', …)    // mở Nâng cao, 'Ngừng kinh doanh' → sheet; chạm nút 'Ngừng kinh doanh' của sheet → deactivate gọi 1 lần; toast 'Đã cập nhật trạng thái kinh doanh của sản phẩm.'
testWidgets('t0_warning_reopens_sheet_with_ack', …)       // backend ném statusWarningsRequireAck → sheet mở lại có 'Cần xác nhận' + 'Sản phẩm vẫn còn tồn kho hiện hành.'; xác nhận → deactivate(confirmAcknowledgeWarnings: true)
testWidgets('t0_double_tap_opens_one_sheet', …)           // chạm 'Ngừng kinh doanh' 2 lần liền → đúng 1 sheet
testWidgets('t0_delete_warning_then_delete', …)           // 'Xoá sản phẩm' → 'Đang kiểm tra điều kiện...' → 'Lưu ý'; xoá → toast 'Sản phẩm đã được xóa thành công.', về danh sách
testWidgets('t0_checklist_cta_opens_units', …)            // p3 thiếu ĐVT: banner → checklist; 'Thiết lập đơn vị' → URL '/products/items/p3/measurement-units'
testWidgets('t0_history_opens_with_name', …)              // dòng Lịch sử → URL '/products/items/p1/change-history', thấy 'Lịch sử thay đổi' + tên sản phẩm
```

- [ ] **Step 2: Chạy, xanh trên code sau F1** — `cd apps/erp && flutter test test/features/catalog/presentation/t2f2_behavior_preservation_test.dart`. Ghi tên ca ở Kết quả. Sau Task 5 các ca phải còn xanh (chỉ đổi cách tìm nút nếu chữ đổi theo Quyết định; `t0_return_from_subscreen_reloads` đổi kỳ vọng thành **đúng 1 lần** — Q5).

### Task 1: Route hộp thoại (navigator gốc)

**Files:**
- Create: `apps/erp/lib/core/router/root_navigator_key.dart`, `apps/erp/lib/features/catalog/presentation/routing/product_subroute_page.dart`, `apps/erp/lib/features/catalog/presentation/widgets/pcc/product_route_dialog.dart`
- Modify: `apps/erp/lib/core/router/app_router.dart` (`navigatorKey`; xoá route top-level `name: 'products.items.pcc.checklist'`, `'products.items.pcc.change-history'`; thêm 2 route con dưới `name: 'products.items.pcc'` và dưới `name: 'products.items.view'` — Q4)
- Test: Create `apps/erp/test/features/catalog/presentation/routing/product_subroute_page_test.dart`

**Interfaces:**
- Produces: `final GlobalKey<NavigatorState> rootNavigatorKey`; `class ProductSubroutePage<T> extends Page<T> { const ProductSubroutePage({required LocalKey key, required double maxWidth, required Widget child}); }` — `child` đọc `ProductSubrouteScope.maybeOf(context)` (`InheritedWidget`, `bool isDialog`, `double maxWidth`; null ⇒ toàn màn, Q1) để tự chọn khuôn; `ProductRouteDialog({required String title, String? subtitle, required Widget body})` (Q3, không `maxWidth`).

- [ ] **Step 1: Viết test (đỏ)** — router thật, fake backend:

```dart
testWidgets('subroute_dialog_over_area_at_1280', …)   // go('/products/items/p1') rồi push '/products/items/p1/change-history' (extra model): thấy ProductRouteDialog 'Lịch sử thay đổi'; bảng danh sách + ngăn PCC vẫn trong cây (find … skipOffstage: false); không có thanh dưới mới
testWidgets('subroute_full_page_at_390', …)           // cùng thao tác ở 390: không ProductRouteDialog; trang có ← ; không thấy thanh dưới
testWidgets('subroute_back_closes_dialog_only', …)    // 1280: router.go('/products/items/p1') → hộp đóng, ngăn PCC p1 còn, URL '/products/items/p1'
testWidgets('subroute_scrim_and_close_pop', …)        // chạm nền mờ → đóng; mở lại, chạm 'Đóng' → đóng; Esc → đóng
testWidgets('subroute_resize_keeps_state', …)         // 1280 mở lịch sử (fake 25 mục, tải 20) → tester.view 700 → còn 20 mục, getChangeHistory gọi 1 lần; về 1280 → lại là hộp thoại
testWidgets('subroute_without_extra_redirects', …)    // go('/products/items/p1/checklist') không extra → URL '/products/items/p1'
testWidgets('subroute_pushed_from_ui_single_pcc', …)  // 390 (PCC vào bằng push từ danh sách) và 1280: chạm dòng 'Lịch sử thay đổi' (UI thật, không router.go) → hộp / trang mở; find.byType(ProductControlCenterPage, skipOffstage: false) findsOneWidget; getControlCenter không gọi thêm khi mở
testWidgets('subroute_from_view_stays_on_view', …)    // push '/products/items/p1/view' (như trợ lý AI) → chạm Lịch sử → URL '/products/items/p1/view/change-history'; không có StoreShell mới; đóng → '/products/items/p1/view'
testWidgets('subroute_view_without_extra_redirects_to_view', …) // go('/products/items/p1/view/checklist') không extra → URL '/products/items/p1/view'
testWidgets('subroute_dialog_built_once', …)          // 1280 mở checklist: find.byType(ProductRouteDialog) findsOneWidget (không bọc 2 lần, Q2)
testWidgets('subroute_page_without_scope_is_full_page', …) // dựng ProductReadinessChecklistPage / ProductChangeHistoryPage trần trong MaterialApp 1280 (không ProductSubroutePage, như catalog_e2e_harness): không lỗi, không ProductRouteDialog, có VPageScaffold
```

- [ ] **Step 2: Chạy, đỏ** — `cd apps/erp && flutter test test/features/catalog/presentation/routing/`
- [ ] **Step 3: Cài đặt** Q1–Q4. `_ProductSubrouteRoute.buildPage` bọc `ProductSubrouteScope(isDialog: isWideLayout(context), maxWidth)` + `Shortcuts/Actions` Esc. Hai trang (`ProductReadinessChecklistPage`, `ProductChangeHistoryPage`) tạm thời: `maybeOf(context)?.isDialog == true` → `ProductRouteDialog(title, subtitle: tên, body: <thân hiện có>)`, còn lại → `VPageScaffold` hiện có (thân viết lại ở Task 4).
- [ ] **Step 4: Chạy, xanh** — lệnh Step 2 + `flutter test test/features/catalog/presentation/pages/product_readiness_checklist_page_test.dart test/features/catalog/presentation/pages/product_change_history_page_test.dart test/features/catalog/presentation/pages/product_readiness_e2e_test.dart test/features/catalog/presentation/pages/product_change_history_e2e_test.dart` (2 file cuối dùng route top-level của `catalog_e2e_harness`, Q1)

### Task 2: Dữ liệu + logic PCC (nhãn, giá trị dòng, version, bỏ khôi phục)

**Files:**
- Modify: `supabase/migrations/20260725019_catalog_search_pcc_price_after_vat.sql` (`get_product_control_center` ~344: thêm `'version', p.version`), `supabase/migrations/20260717007_catalog_product_price_band_change_history_direct.sql` (Q23, dòng ~864 + header `Depends on`), `supabase/tests/catalog_th02.sql` (2 ca)
- Modify: `apps/erp/lib/features/catalog/data/models/product_control_center.dart` (`version`), `data/product_repository.dart` (bỏ `restore` 620-650), `logic/product_control_center_cubit.dart` (`expectedVersion`, tự tải lại khi `staleProductVersion`), `logic/product_soft_delete_cubit.dart` + `_state.dart` (Q20, Q22)
- Create: `apps/erp/lib/features/catalog/logic/product_control_center_view.dart`
- Modify: `apps/erp/lib/features/catalog/presentation/utils/product_change_history_formatters.dart` (Q24)
- Test: `test/features/catalog/logic/product_control_center_cubit_test.dart`, `logic/product_soft_delete_cubit_test.dart` (xoá ca restore), Create `logic/product_control_center_view_test.dart`, `presentation/utils/product_change_history_formatters_test.dart`, `data/product_rpc_parity_test.dart` (bỏ restore), `support/fake_catalog_repositories.dart` + `fake_catalog_backend.dart` (bỏ restore; trả `version`; `getChangeHistory` trả `actor_display_name` tên)

**Interfaces:**
- Produces (logic, `product_control_center_view.dart`):
  - `({String label, VComponentTone tone})? productStatusBadge({required bool loaded, required ProductBusinessStatus status, required bool ready})` (Q6).
  - `int productRequiredBlockerCount(ProductReadinessSummaryDto s)` (bỏ `missing_image`, Q7).
  - `String productDangerSubtitle(ProductBusinessStatus s)` (← `dangerSubtitle`).
  - `String productProfileStockText(ProductStockCardDto stock)` (← `profileStockText` + "Chưa thiết lập" hiện có ở `product_control_center_profile_card.dart:29-32`).
  - `String productListPriceText(ProductPriceBandCardDto b)` → "Giá niêm yết: <tiền> | --".
  - `String productPriceBandSubtitle(ProductPriceBandCardDto b)` (← `_priceBandSubtitle` `product_control_center_operational_section.dart:61-97`, chép nguyên).
  - `typedef ProductRowValue = ({String value, String? sub, bool missing});` + `ProductRowValue productNarrowRowValue(ProductControlCenterDto pcc, ProductPccRow row)`; `enum ProductPccRow { profile, images, units, note, basePrice, priceBand, stock, history }`; `ProductRowValue productNarrowGroupValue(CustomFieldGroupCardDto g)` (Q12).
  - `String productWebRowSubtitle(ProductControlCenterDto pcc, ProductPccRow row)` (chữ section hiện có, Q12).
  - `String? productChecklistCta(String code)` (← `ctaLabel`).
- Produces (dữ liệu): `ProductProfileSummaryDto.version` (`int?`); `ProductControlCenterCubit.deactivateProduct(id, {confirmAcknowledgeWarnings, int? expectedVersion})`, `reactivateProduct(id, {int? expectedVersion})`; `ProductSoftDeleteCubit.deleteProduct({…, int? expectedVersion})` (đã có tham số).
- Produces (định dạng): `String productHistoryValueText(ProductChangeHistoryEntryDto e)` (Q24); `String productHistoryDay(DateTime)` → "dd/MM/yyyy" ICT; `String productHistoryTime(DateTime)` → "HH:mm" ICT.

- [ ] **Step 1: Viết test (đỏ)**

```dart
// product_control_center_view_test.dart
test('badge', …)                 // loaded false → null; inactive + ready → ('Ngừng KD', neutral); active ready → ('Sẵn sàng bán', success); active !ready → ('Thiếu dữ liệu', danger)
test('required blocker count excludes image', …)   // [missing_image] → 0; [missing_image, missing_price, missing_price_band] → 2
test('danger subtitle', …)       // active → 'Ngừng kinh doanh · Xoá sản phẩm'; inactive → 'Kinh doanh lại · Xoá sản phẩm'
test('narrow row values', …)     // sku null → ('Chưa có mã SKU', missing); units null → ('Thiếu', missing); basePrice 80000 → '80.000 đ'; band list 125000 floor 110000 rule 'Khung giá mặc định' → ('125.000 đ', 'Sàn 110.000 đ · Khung giá mặc định'); custom → '… · Giá riêng'; pending → ('Chờ giá cơ sở', 'Đã cấu hình'); stock 24 'hộp' → '24 hộp'; note '' → 'Chưa có'; history rỗng → 'Chưa có'; history 2026-11-20 → ('20/11', 'Cập nhật khung giá')
test('group value', …)           // 1/4 + hasRequiredMissing → ('1/4', 'Thiếu thông tin bắt buộc', missing)
test('web row subtitles keep current copy', …)   // profile 'AMX500 · 8936012345678'; images '3 ảnh'; basePrice missing → 'Thiếu Giá cơ sở định giá' (missingMessage); history '… · 2026-11-20'
// product_change_history_formatters_test.dart (thêm)
test('status values in words', …) // statusChanged before 'active' after 'inactive' → 'Đang kinh doanh — Ngừng kinh doanh'; masked → '*** — ***'
test('day and time ICT', …)      // 2026-11-20T08:42Z → '20/11/2026', '15:42'
// product_control_center_cubit_test.dart (thêm)
test('deactivate sends expected version', …)      // pcc version 7 → repository.deactivate(expectedVersion: 7)
test('stale version shows message and reloads', …) // ném staleProductVersion → actionErrorMessage 'Sản phẩm đã được cập nhật ở nơi khác. Vui lòng tải lại.'; getControlCenter gọi thêm 1 lần
// product_soft_delete_cubit_test.dart (thêm)
test('delete_stale_version_message', …)           // ném AppException staleProductVersion → errorMessage đúng câu trên
```

SQL (`catalog_th02.sql`, cuối khối PCC): `get_product_control_center` có khoá `version` bằng `catalog.products.version`; `get_product_change_history` của sản phẩm vừa sửa bởi thành viên có tên → `actor_display_name` = tên hiển thị (không phải 8 ký tự). Sai → `raise exception 'FAIL: …'`.

- [ ] **Step 2: Chạy, đỏ** — `cd apps/erp && flutter test test/features/catalog/logic/ test/features/catalog/presentation/utils/`
- [ ] **Step 3: Cài đặt** + sửa fake / parity (Q20). `grep -rn "restoreProduct\|ProductRestoreConfirmDialog\|\.restore(\|ProductSoftDeleteStatus.restor" apps/erp/lib apps/erp/test` → rỗng.
- [ ] **Step 4: Chạy, xanh** — lệnh Step 2 + `flutter test test/features/catalog/data/`
- [ ] **Step 5: Người dùng chạy** `tools/db_check.sh catalog` (xanh).

### Task 3: PCC web (ngăn) + iPhone + tải lại khi về

**Files:**
- Create: `apps/erp/lib/features/catalog/presentation/widgets/pcc/product_detail_pane.dart`, `pcc/product_control_center_narrow.dart`, `pcc/product_pcc_parts.dart` (`ProductReadinessBanner`, `_SkelCard` → `ProductPccSkeleton(wide)`, `ProductPccActions` — gom các hàm `_open*` từ body cũ, không `await`), `pcc/product_subroute_return_listener.dart`
- Modify: `presentation/pages/product_control_center_page.dart` (Q6, Q10, Q11, Q14; bỏ leading × tạm F1)
- Delete: các widget Q27 trừ `product_lifecycle_bottom_sheets`, `product_delete_confirm_dialog`, `product_readiness_checklist_body`, `product_change_history_item`, `product_price_band_history_change` (Task 4, 5)
- Test: Modify `test/features/catalog/presentation/pages/product_control_center_page_test.dart` (ca `t93_sp04_banner_by_readiness` sửa ca chỉ thiếu ảnh; tìm thẻ bằng chữ), `pages/product_readiness_e2e_test.dart` (`ready to sell…` giữ); Create `test/features/catalog/presentation/widgets/pcc/product_detail_pane_test.dart`, `pcc/product_control_center_narrow_test.dart`; Modify `test/features/catalog/presentation/catalog_t2f1_area_test.dart` (`pane_has_close_button` → nút × của `ProductDetailPane`); **Modify `test/features/catalog/catalog_e2e_harness.dart`** (bỏ import `product_control_center_section_card.dart` dòng 16; các hàm mở thẻ dòng 335–429 đổi `find.widgetWithText(ProductControlCenterSectionCard, X)` → chạm dòng theo chữ `find.text(X)` (cuộn tới bằng `scrollUntilVisible` nếu cần), giữ tên hàm để 16 file test dùng harness không đổi) và **`test/features/catalog/presentation/pages/product_manual_base_price_e2e_test.dart`** (dòng 4, 137 như trên) — review 2026-12-08: không sửa thì xoá `section_card` làm vỡ biên dịch

**Interfaces:**
- Consumes: Task 2 (`product_control_center_view.dart`), F1 (`ProductThumb`, `ProductAreaWide`).
- Produces: `ProductDetailPane({required ProductControlCenterState state, required ProductListItemModel product, required ProductPccActions actions, required VoidCallback onClose})`; `ProductControlCenterNarrow({required ProductControlCenterState state, required ProductListItemModel product, required ProductPccActions actions})`; `ProductSubrouteReturnListener({required String productId, required VoidCallback onReturned, required Widget child})`; `class ProductPccActions { openProfile, openImages, openUnits, openStock, openBasePrice, openPriceBands, openGroup(CustomFieldGroupCardDto), openNote, openHistory, openChecklist, deactivate, reactivate, delete }` (mỗi trường `VoidCallback?` / `ValueChanged`; null → dòng mờ).

- [ ] **Step 1: Viết test (đỏ)**

```dart
// product_detail_pane_test.dart (ngăn 560 × 800)
testWidgets('head shows thumb name badge facts close', …)  // 'Amoxicillin 500mg', 'Sẵn sàng bán', 'Giá niêm yết: 125.000 đ', 'Tồn (hộp): 24', tooltip 'Đóng'
testWidgets('groups and rows in order', …)                  // 'Thông tin sản phẩm' rồi 'Hồ sơ sản phẩm','Ảnh sản phẩm','Đơn vị đo lường','Thông tin dược','Ghi chú'; 'Giá & tồn kho' rồi 'Giá cơ sở','Khung giá','Tồn kho' ('Xem tồn kho'); 'Lịch sử thay đổi' ('Xem')
testWidgets('inactive badge and danger subtitle', …)        // sp6 → 'Ngừng KD'; 'Kinh doanh lại · Xoá sản phẩm'; mở Nâng cao → 'Kinh doanh lại','Xoá sản phẩm'
testWidgets('loading: no badge, skeleton, title from list', …)
testWidgets('error: message and retry reloads', …)          // 'Sản phẩm không tồn tại hoặc đã bị xoá.' + 'Thử lại' → loadControlCenter gọi lại
testWidgets('banner counts required only', …)               // chỉ thiếu ảnh → không 'Cần bổ sung'; thiếu giá + khung → 'Cần bổ sung (2)'
testWidgets('row tap and text button both open', …)         // chạm dòng 'Ghi chú' → openNote; chạm 'Sửa' của Hồ sơ → openProfile
// product_control_center_narrow_test.dart (390 × 844)
testWidgets('hero, groups, values, chevrons', …)            // 'Thông tin', 'AMX500', '3 ảnh', 'hộp', '4/4', 'Đã điền'; 'Giá & tồn kho', '80.000 đ', '125.000 đ', 'Sàn 110.000 đ · Khung giá mặc định', '24 hộp'
testWidgets('missing values in danger', …)                  // sp5: 'Thiếu' ×3 màu danger
testWidgets('advanced collapsed by default', …)             // không thấy 'Ngừng kinh doanh' tới khi chạm 'Nâng cao'
testWidgets('text scale 2 at 320 no overflow', …)
// product_control_center_page_test.dart / catalog_t2f1_area_test.dart (thêm)
testWidgets('return_from_subscreen_reloads_once', …)        // 1280: mở '/products/items/p1/checklist' rồi router.go('/products/items/p1') → getControlCenter +1 đúng 1 lần, onMutated 1 lần
testWidgets('return_from_history_no_reload', …)             // '/change-history' → về: getControlCenter không thêm
testWidgets('return_to_view_reloads_once', …)               // 390 + 1280: PCC ở '/products/items/p1/view' → banner → checklist → về → getControlCenter +1 đúng 1 lần
testWidgets('deleted_product_by_url_shows_error', …)        // backend: p1 soft_deleted → go('/products/items/p1') → 'Sản phẩm không tồn tại hoặc đã bị xoá.', không 'Hồ sơ sản phẩm', không 'Nâng cao'
testWidgets('reload_keeps_content', …)                      // 390 + 1280: PCC p1 đã tải, cuộn xuống; backend getControlCenter chờ Completer; mở checklist rồi về → trong lúc tải lại: không khung xương, nhãn 'Sẵn sàng bán' còn, 'Hồ sơ sản phẩm' còn, vị trí cuộn không đổi
testWidgets('reload_failure_keeps_content', …)              // PCC p1 đã tải; lần tải sau ném lỗi → toast danger câu lỗi; nội dung + nhãn còn, không 'Thử lại'
```

- [ ] **Step 2: Chạy, đỏ** — `cd apps/erp && flutter test test/features/catalog/presentation/widgets/pcc/ test/features/catalog/presentation/pages/product_control_center_page_test.dart`
- [ ] **Step 3: Cài đặt** theo "Code prototype", bảng ánh xạ, Q5, Q6, Q10–Q16. Trang: `isWideLayout` → `ProductDetailPane(onClose: () => context.go('/products/items'))`; hẹp → `ProductControlCenterNarrow`. Lấy `ProductPccActions` từ trang (trang giữ `_withBottomSheetGuard`).
- [ ] **Step 4: Chạy, xanh** — lệnh Step 2 + `flutter test test/features/catalog/presentation/catalog_t2f1_area_test.dart test/features/catalog/presentation/pages/ test/features/catalog/presentation/catalog_5w_behavior_preservation_test.dart test/features/catalog/presentation/t2f2_behavior_preservation_test.dart` (`pages/` gồm các e2e dùng `catalog_e2e_harness`). Kiểm: `grep -rn "ProductControlCenterSectionCard\|product_control_center_section_card" apps/erp/lib apps/erp/test` → rỗng.

### Task 4: Checklist (SP-21) + Lịch sử (SP-22)

**Files:**
- Create: `apps/erp/lib/features/catalog/presentation/widgets/pcc/product_readiness_checklist_view.dart`, `pcc/product_change_history_view.dart`
- Modify: `apps/erp/lib/features/catalog/presentation.dart` (bỏ dòng 43 `export 'presentation/widgets/product_readiness_checklist_body.dart';`), `presentation/pages/product_readiness_checklist_page.dart` (thân → view; khuôn theo `ProductSubrouteScope.maybeOf`), `pages/product_change_history_page.dart` (thân → view), `logic/product_change_history_cubit.dart` + `_state.dart` (Q26)
- Delete: `widgets/product_readiness_checklist_body.dart`, `widgets/product_change_history_item.dart`, `widgets/product_price_band_history_change.dart`
- Test: Modify `test/features/catalog/presentation/pages/product_readiness_checklist_page_test.dart`, `pages/product_change_history_page_test.dart`, `logic/product_change_history_cubit_test.dart`; chuyển 4 ca của `widgets/product_change_history_item_test.dart` sang `widgets/pcc/product_change_history_view_test.dart` (giữ điều kiện) rồi xoá file cũ

**Interfaces:**
- Produces: `ProductReadinessChecklistView({required ProductReadinessViewDto view, required ValueChanged<String> onAction, required bool compact})` (compact = iPhone); `ProductChangeHistoryView({required ProductChangeHistoryState state, required ScrollController controller, required VoidCallback onRetry, required bool compact})`; cubit `loadHistory` chặn trùng, `ProductChangeHistoryState.loadMoreError`, `clearLoadMoreError()`.

- [ ] **Step 1: Viết test (đỏ)**

```dart
// checklist
testWidgets('required numbered and recommended image', …)  // blockers [missing_image, missing_price, missing_price_band] → 'Cần bổ sung (2)', '1','2', 'Thiếu giá', 'Thiếu khung giá bán'; 'Nên bổ sung', 'Chưa có ảnh sản phẩm', 'Quản lý ảnh'
testWidgets('dialog subtitle uses same count', …)          // 1280: 'Amoxicillin 500mg · Cần bổ sung (2)'
testWidgets('no blockers', …)                              // 'Sản phẩm đã sẵn sàng vận hành.'
// (b2_*, g7_* có sẵn giữ nguyên điều kiện)
// lịch sử
testWidgets('narrow groups by day with time and actor', …) // '20/11/2026', '15:42', 'Cập nhật khung giá — hộp', 'Cách tính', 'Nguyên nhân: Thao tác trực tiếp', 'bởi Lan Anh'
testWidgets('wide table columns', …)                       // 'Thời gian','Thay đổi','Chi tiết','Người làm'; '2026-11-20 15:42'; dòng không chi tiết → '—'
testWidgets('status values in words', …)                   // 'Ngừng kinh doanh — Đang kinh doanh'
// cubit
test('ignores load while loading', …)                      // gọi loadHistory 3 lần liền khi đang tải → getChangeHistory 1 lần
test('page 2 failure keeps items and sets loadMoreError', …) // 20 mục, trang 2 ném → status success, items 20, loadMoreError != null; clearLoadMoreError → null; loadHistory lại → gọi offset 20
test('refresh not blocked by pending load more', …)        // đang tải trang 2 (Completer) → loadHistory(refresh: true) gọi offset 0; trang 2 về sau bị bỏ, items = kết quả refresh
testWidgets('load more failure toasts once', …)            // 'Không tải thêm được' 1 lần
```

- [ ] **Step 2: Chạy, đỏ** — `cd apps/erp && flutter test test/features/catalog/presentation/widgets/pcc/ test/features/catalog/presentation/pages/product_readiness_checklist_page_test.dart test/features/catalog/presentation/pages/product_change_history_page_test.dart test/features/catalog/logic/product_change_history_cubit_test.dart`
- [ ] **Step 3: Cài đặt** Q8, Q9, Q24–Q26 theo `checklistPage` / `checklistDialog` / `historyTimeline` / `historyDialog`.
- [ ] **Step 4: Chạy, xanh** — lệnh Step 2 + `flutter test test/features/catalog/presentation/pages/product_readiness_e2e_test.dart test/features/catalog/presentation/pages/product_change_history_e2e_test.dart` + `cd apps/erp && dart analyze lib test` (barrel `presentation.dart` không còn trỏ file đã xoá).

### Task 5: Xác nhận vòng đời / xoá

**Files:**
- Create: `apps/erp/lib/features/catalog/presentation/widgets/pcc/product_lifecycle_confirm.dart` (`showProductLifecycleConfirm`, `ProductLifecycleDialog`, `ProductLifecycleSheet`, `ProductLifecycleProduct`, `_WarnBox`)
- Modify: `presentation/widgets/product_delete_confirm_dialog.dart` (Q17, Q19, Q21), `pages/product_control_center_page.dart` (gọi hàm mới, `expectedVersion`)
- Delete: `widgets/product_lifecycle_bottom_sheets.dart`, `widgets/product_restore_confirm_dialog.dart`
- Test: Create `test/features/catalog/presentation/widgets/pcc/product_lifecycle_confirm_test.dart`; Modify `pages/product_soft_delete_e2e_test.dart`

**Interfaces:**
- Produces: `enum ProductLifecycleKind { deactivate, reactivate }`; `Future<void> showProductLifecycleConfirm(BuildContext context, {required ProductLifecycleKind kind, required ProductLifecycleProduct product, required VoidCallback onConfirm, List<ProductBusinessStatusWarningDto>? warnings})`; `ProductLifecycleProduct.fromControlCenter(ProductControlCenterDto)`; `ProductDeleteConfirmDialog.show(context, {required cubit, required String productId, required ProductLifecycleProduct product, int? expectedVersion, VoidCallback? onDeleted})`.

- [ ] **Step 1: Viết test (đỏ)**

```dart
testWidgets('narrow sheet: product card and stacked buttons', …)  // 390: 'Ngừng kinh doanh sản phẩm này?', 'AMX500 · Tồn 24 hộp', nút 'Ngừng kinh doanh' ở trên 'Huỷ' (dy nhỏ hơn)
testWidgets('lifecycle_dialog_at_900', …)                         // 900: Dialog (không BottomSheet), tiêu đề + câu, thẻ 'Amoxicillin 500mg' + 'AMX500', 'Huỷ' | 'Ngừng kinh doanh' cùng hàng canh phải
testWidgets('warning box', …)                                     // warnings → 'Cần xác nhận', '• ', 'Sản phẩm vẫn còn tồn kho hiện hành.'
testWidgets('reactivate copy', …)                                 // 'Kinh doanh lại sản phẩm này?', 'Sản phẩm sẽ xuất hiện lại khi tạo đơn và nhập hàng.'
testWidgets('delete states web', …)                               // 1280: đang kiểm tra → 'Đang kiểm tra điều kiện...' + chỉ 'Huỷ'; cảnh báo → 'Lưu ý'; blocker → 'Sản phẩm "Amoxicillin 500mg" không thể xóa vì:' + chỉ 'Đóng'; đang xoá → 'Đang xóa...', không nút, chạm nền không đóng
testWidgets('delete sends expected version', …)                   // pcc version 7 → delete(expectedVersion: 7)
testWidgets('delete success web goes to list with toast', …)      // URL '/products/items', toast 'Sản phẩm đã được xóa thành công.', danh sách tải lại
```

- [ ] **Step 2: Chạy, đỏ** — `cd apps/erp && flutter test test/features/catalog/presentation/widgets/pcc/product_lifecycle_confirm_test.dart`
- [ ] **Step 3: Cài đặt** Q17–Q19, Q21.
- [ ] **Step 4: Kiểm không còn đường cũ** — `grep -rn "showVAdaptiveSheet\|VListDetailLayout\|isSplit" apps/erp/lib/features/catalog/presentation/widgets/pcc apps/erp/lib/features/catalog/presentation/widgets/product_delete_confirm_dialog.dart apps/erp/lib/features/catalog/presentation/pages/product_control_center_page.dart` → rỗng.
- [ ] **Step 5: Chạy, xanh** — lệnh Step 2 + `flutter test test/features/catalog/presentation/pages/product_soft_delete_e2e_test.dart test/features/catalog/presentation/t2f2_behavior_preservation_test.dart`

### Task 6: Golden + đối chiếu ảnh + tài liệu

**Files:**
- Create: `apps/erp/test/features/catalog/presentation/t2f2_pcc_golden_test.dart`
- Modify: `docs/refactor/PLAN.md` (dòng Theme 2: T2-F2 trạng thái), `docs/refactor/CHECKLIST.md` (SP-04, SP-21, SP-22), `docs/requirements/TH-02-san-pham-va-gia-ban.md` (US-03.1 AC-02 ghi "banner đếm blocker bắt buộc"; US-03.6 FR-01 "Cần bổ sung" / "Nên bổ sung"; US-08.5 FR-02 ghi đã sửa T2-F2), `specs/themes/theme-02/03.design/prototype/html/README.md` (đợt 2 điểm 39–64: ghi "đã sửa T2-F2" các điểm 39, 41, 42, 43, 44, 47, 49, 51–52 (khôi phục bỏ), 53, 57, 58, 61, 62, 63, 64)

**Interfaces:**
- Consumes: dữ liệu `app/pcc.js` (`PCC`, `HIST`) chép thành DTO trong test; ảnh minh hoạ → ô trống `ProductThumb`.

- [ ] **Step 1: Golden** theo khuôn `partner_list_golden_test.dart` (`loadInterFont`, `repoRoot()`; ghi `docs/refactor/plans/T2/img/T2-F2/flutter-<ca>-<rộng>.png`): mọi ca ở bảng Ảnh × 390 / 1280 (web dựng cả khu: `StoreShell` + `ProductAreaWide` + ngăn), cộng 5 ca 840 / 900.
- [ ] **Step 2: Chạy** — `cd apps/erp && flutter test test/features/catalog/presentation/t2f2_pcc_golden_test.dart --update-goldens`
- [ ] **Step 3: So từng cặp ảnh**; sửa lệch > 2 px; lệch chấp nhận ghi ở Kết quả (mục "Lệch có chủ đích" + ảnh minh hoạ, icon).
- [ ] **Step 4: Kiểm toàn phạm vi** — `cd apps/erp && flutter test test/features/catalog && dart analyze lib test && dart run tool/check_feature_imports.dart`. Kỳ vọng: PASS; không info / warning mới; không vi phạm import mới.
- [ ] **Step 5: Tài liệu** (Files ở trên); liệt kê toàn bộ file đã sửa ở Kết quả.

## Kiểm tay (người dùng)

- [ ] DB: `tools/db_check.sh catalog` xanh; reset Dev khi đồng ý (sửa 2 migration đã áp).
- [ ] Web 1280: ngăn PCC; Nâng cao → Ngừng KD (có / không cảnh báo), Kinh doanh lại, Xoá (lưu ý); banner → checklist hộp thoại → CTA; Lịch sử hộp thoại (tên người, trạng thái bằng chữ, cuộn tải thêm); Back trình duyệt đóng hộp; sau xoá bấm Back → báo lỗi.
- [ ] Web 900: ngăn đè + hộp vòng đời / checklist / lịch sử là hộp thoại.
- [ ] iPhone: PCC nhóm dòng, Nâng cao gập, sheet thẻ sản phẩm + 2 nút dọc, checklist đánh số, lịch sử theo ngày; sửa ở màn con rồi về → PCC mới.
- [ ] CHECKLIST SP-04, SP-21, SP-22 cột "Mới".

## Kết quả

Làm 2026-12-08. Sổ ghi quyết định trong lúc làm: `.superpowers/sdd/T2-F2-pcc-vong-doi/progress.md`.

**Task 0** (`test/features/catalog/presentation/t2f2_behavior_preservation_test.dart`, 7/7 trước và sau): `t0_return_from_subscreen_reloads` (nay đòi đúng +1 lần), `t0_deactivate_confirm_calls_rpc_once`, `t0_warning_reopens_sheet_with_ack`, `t0_double_tap_opens_one_sheet`, `t0_delete_warning_then_delete`, `t0_checklist_cta_opens_units`, `t0_history_opens_with_name`.

**File tạo** (dưới `apps/erp/lib/`): `core/router/root_navigator_key.dart`; `features/catalog/logic/` `product_control_center_view.dart`, `product_change_history_labels.dart`; `features/catalog/presentation/routing/product_subroute_page.dart`; `presentation/widgets/pcc/` `product_route_dialog.dart`, `product_subroute_return_listener.dart`, `product_pcc_parts.dart`, `product_detail_pane.dart`, `product_control_center_narrow.dart`, `product_readiness_checklist_view.dart`, `product_change_history_view.dart`, `product_lifecycle_confirm.dart`.

**File sửa chính:** `app_router.dart`, `product_control_center_page.dart`, `product_readiness_checklist_page.dart`, `product_change_history_page.dart`, `product_delete_confirm_dialog.dart`, `product_area_wide.dart`, cubit vòng đời / lịch sử / xoá, model PCC, `product_repository.dart`; SQL `20260725019…` (thêm `version`), `20260717007…` (tên người làm), `supabase/tests/catalog_th02.sql` (Ca 12).

**File xoá:** 10 widget PCC cũ, `product_lifecycle_bottom_sheets`, `product_restore_confirm_dialog`, `product_readiness_checklist_body`, `product_change_history_item`, `product_price_band_history_change` (và test của item).

**Lệch ảnh chấp nhận** (golden `t2f2_pcc_golden_test.dart`, 64 ảnh):
- Theo plan: `ready-no-image` không banner; banner / checklist đếm 3 thay vì 4 (không tính ảnh), có khối "Nên bổ sung"; lịch sử ghi tên người + trạng thái bằng chữ.
- Tiền PCC "125,000 đ" (định dạng app, như T2-F1); riêng chi tiết khung giá trong lịch sử vẫn "125.000 đ".
- Icon `VIcons.error` là vòng ✕, prototype vẽ vòng ! (đúng bảng ánh xạ, do design system).
- Web: toast trong hộp checklist rộng hết khung, prototype đặt góc phải dưới (`VToast` của design system).
- Môi trường test: không tải ảnh mạng, không có font emoji; vạch khung xương nhạt do bắt giữa nhịp nhấp nháy; câu lỗi lịch sử lấy từ `AppException`.

**Kiểm** (2026-12-08): `flutter test test/features/catalog` → 703 đạt, 23 lỗi sẵn có, 0 lỗi mới; `dart analyze lib test` sạch; `check_feature_imports` còn 89 vi phạm có sẵn, không file nào của F2. Chưa chạy lệnh DB, chưa kiểm tay trên thiết bị.

Test ngoài catalog có đụng router (15 file): 171 đạt, 10 lỗi `home_golden_test` — đỏ y hệt trên bản `HEAD` sạch (không nằm trong `TEST-BASELINE.md`).

## Review

<!-- Claude ghi sau khi người dùng code xong -->
