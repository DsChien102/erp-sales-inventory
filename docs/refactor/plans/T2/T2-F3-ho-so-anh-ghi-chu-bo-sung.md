# T2-F3 Hồ sơ (SP-05) + Ảnh (SP-06) + Ghi chú (SP-07) + Nhóm thông tin bổ sung (SP-08) — Implementation Plan

> Phase: 10-8 (Theme 2 về Flutter) · Trạng thái: Plan ✅ (duyệt 2026-12-08, kể cả các mục "mặc định Claude chọn"; bổ sung review 2026-12-08 đã duyệt — Q3, Q4, Q8, Q9, Q13, Q16, Q20 sửa; Task 1, 2, 5 thêm file / test; Kiểm tay thêm Back trình duyệt) | Làm ✅ (2026-12-09; còn kiểm tay) | Review ⚠️ 2026-12-09 — R1, R2 đã sửa; còn R3 (nên bổ sung), R4 (người dùng quyết)
> **Điều kiện bắt đầu: T2-F2 Làm ✅** (dùng `rootNavigatorKey`, `ProductSubroutePage`, `ProductSubrouteScope`, `ProductRouteDialog`, `ProductPccActions`, `ProductSubrouteReturnListener`, `ProductProfileSummaryDto.version` của F2). Số dòng trong plan là code **sau F2**; chỗ nào F2 xoá / dời thì gọi theo tên.
> Tài liệu: PLAN.md mục 10-8 dòng "Theme 2 (TH-02)"; TH-02 US-03.2…03.5, mục 5.6, mục 6.4 (câu lỗi), KI-23; CHECKLIST SP-05…08.

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking. **Không có bước commit** (AGENTS.md): xong mỗi task liệt kê file đã sửa ở mục Kết quả.

**Goal:** Bốn màn con SP-05…08 trên web thành **hộp thoại biểu mẫu 560 giữ route** trên khu Sản phẩm (đầu "<tiêu đề>" + tên sản phẩm + ×, thân cuộn, chân "Huỷ | Lưu thay đổi" canh phải) đúng prototype đã chốt; iPhone giữ bố cục Flutter hiện tại, chỉ sửa lỗi. Sửa kèm: lưu hồ sơ làm **mất ghi chú**, lưu ghi chú **đè hồ sơ bằng dữ liệu cũ**, không gửi `version`, câu lỗi sai TH-02, nhóm bổ sung tải lỗi không thử lại được, chọn tệp ảnh trên web hỏng; SP-08 hỏi "Thoát mà không lưu?" khi rời lúc đã sửa (CHECKLIST).

**Architecture:** 4 route thành route con của `/products/items/:productId` (và `/view`) ở navigator gốc, dựng bằng `ProductSubroutePage(maxWidth: 560)` của F2. Mỗi trang giữ cubit + controller trong State **trên** chỗ rẽ khuôn; `ProductSubrouteScope.of(context).isDialog` → `ProductFormDialog` (← `formDialog`, mới, dùng `ProductRouteDialog` + chân), không → khuôn iPhone hiện có. Thân web lấy từ `profileFields` / `imagesBody` / `noteFields` / `customFieldInputs`. Hồ sơ, Ghi chú, Ảnh nhận `ProductListItemModel` dựng **từ PCC vừa tải** (thêm `description`, `version`) và gửi đủ trường. SP-08 chặn rời bằng `PopScope` (nút, nền mờ, Esc, vuốt iOS) + `GoRoute.onExit` (Back trình duyệt) qua `ProductLeaveGuard`.

**Tech Stack:** Flutter 3.44.8, flutter_bloc, go_router 17.5.0, `c45_design_system` 1.10.0, `desktop_drop` 0.7.1 (đã có trong pubspec, hỗ trợ web), `image_picker`, `file_picker` 11.

**Spec:** thiết kế "Theme 2 về Flutter" duyệt trong chat 2026-12-07 (chép ở T2-F1 mục "Thiết kế đã duyệt": màn con web là hộp thoại giữ route; "SP-05…08 iPhone giữ bố cục Flutter, chỉ sửa lỗi"). Nguồn hình: `app/pcc-web.js` (`formDialog`, `imagesBody`), `app/sub.js` (`profileFields`, `noteFields`, `customFieldInputs`, trang iPhone), `app/main.js` (nhánh `profile` / `images` / `note` / `custom-fields`), `styles/t2.css` (thư mục `specs/themes/theme-02/03.design/prototype/html/`).

## Global Constraints

- Như T2-F1, T2-F2. Giữ `Key`: `wgt_e07_u01_fr01_01` (Hồ sơ), `wgt_e07_u01_fr02_01` (Ảnh), `wgt_note_edit_page` (Ghi chú), `input_profile_name`, `input_profile_sku`, `input_profile_barcode`, `switch_profile_tracking_mode`, `switch_profile_expiry_required`, `text_profile_tracking_locked`, `text_profile_form_error`, `btn_profile_maintenance_save`, `btn_images_maintenance_save`, `input_product_note`, `btn_note_save`, `btn_unsaved_stay`, `btn_unsaved_leave` — **cả hai khuôn** (hộp thoại và trang).
- Chữ giữ nguyên trừ điều ghi ở Quyết định. Không đổi RPC (chữ ký, ngữ nghĩa). Không migration.
- Không sửa `c45_design_system`. Widget mới trong `features/catalog/presentation/`; không import `presentation/` của feature khác.
- Chỉ chạy test liệt kê ở từng task; **không** `flutter test` toàn app. `cd apps/erp && dart run tool/check_feature_imports.dart` không thêm vi phạm.

## Quyết định

| # | Quyết định | Lý do |
|---|---|---|
| Q1 | **Route**: xoá 4 route top-level `/products/items/:productId/profile-maintenance`, `/images-maintenance`, `/note`, `/custom-fields/edit` (khai báo **trước** ShellRoute nên khớp trước). Thêm vào `routes:` của `GoRoute(':productId')` trong khu Sản phẩm **và** của `/products/items/:productId/view` (như F2 Q4): `GoRoute(path: 'profile-maintenance' \| 'images-maintenance' \| 'note' \| 'custom-fields/edit', name: <giữ>, parentNavigatorKey: rootNavigatorKey, redirect: <giữ — kiểu `extra` như cũ>, pageBuilder: (c, s) => ProductSubroutePage(key: s.pageKey, maxWidth: 560, child: <trang>))`. Route `/view/...` dùng `name` có hậu tố `.view` (go_router cấm trùng `name`) | Thiết kế đã duyệt; F2 Q4 |
| Q2 | **Đường dẫn gốc khi đẩy**: hàm thuần `String productPccBase(String location)` (`presentation/routing/product_pcc_base.dart`) — trả phần khớp `^/products/items/[^/]+(/view)?` của `location` (bỏ query). `ProductPccActions.openProfile/openImages/openNote/openGroup` (F2) đẩy `'${ProductPccLocation.of(context).base}/<x>'`; checklist (`ProductReadinessChecklistPage`, là route ở navigator gốc nên **không** có `ProductPccLocation`) đẩy `'${productPccBase(GoRouterState.of(context).matchedLocation)}/images-maintenance'` và `/custom-fields/edit` | Checklist mở từ `/view` phải đẩy về `/view/...` (F2 Review Focus 0) |
| Q3 | **Khung hộp thoại biểu mẫu** (← `formDialog` + `.t2fd*`): F2 `ProductRouteDialog` thêm `Widget? footer` (đặt dưới thân, không cuộn). **Đổi của F2 (review 2026-12-08):** nút × của `ProductRouteDialog` (F2 Q3 đang `context.pop()`) và nền mờ của `ProductSubroutePage` (F2 Q2 `GestureDetector(onTap: pop)`) gọi `Navigator.of(context).maybePop()` — `pop` bỏ qua `PopScope` nên SP-08 (Q20) không hỏi được; checklist / lịch sử của F2 không có `PopScope` nên hành vi không đổi. Mới `ProductFormDialog({required String title, String? subtitle, required List<Widget> groups, Widget? footer})` (`widgets/pcc/product_form_dialog.dart`; **không** nhận `maxWidth` — bề ngang do route đặt, F2 Q3): thân `SingleChildScrollView` đệm 20/24/8 (`t2fd-body`), giữa các nhóm `Divider` cao 1 `borderDefault` lề dọc 16 (`t2fd-hr`). `ProductFormDialogFooter({required VoidCallback? onCancel, required VoidCallback? onSave, required bool saveEnabled, bool isLoading = false, String saveLabel = 'Lưu thay đổi', Key? saveKey})` (← `.t2fd-foot`): đệm 16/24/24, `Row(end)` khe 12, `VButton.secondary` "Huỷ" + `VButton` chính, cao 40, rộng tối thiểu 88; đang lưu → nút chính vòng quay, "Huỷ" vẫn bấm được (như `ProductFormBottomBar`) | `pcc-web.js:150-159`, `t2.css:857-865`; ảnh `proto-profile__*-1280` |
| Q4 | **Một State cho hai khuôn**: controller, cubit, `PopScope` nằm trong State trang; `build` rẽ `ProductSubrouteScope.maybeOf(context)?.isDialog ?? false` ngay dưới `BlocListener` (`maybeOf` có sẵn ở F2 Q2; dùng `maybeOf` vì `catalog_e2e_harness.dart` dựng trang ngoài `ProductSubroutePage`). Kéo cửa sổ 1280 ↔ 700 không mất chữ đang gõ | F2 Q2: một lớp route cho cả 2 khổ |
| Q5 | **Hồ sơ web** (← `profileFields`): nhóm 1 = "Tên nội bộ" * · khe 16 · "Tên thương mại" · khe 16 · hàng "SKU" \| "Barcode" (khe 16, canh trên); nhóm 2 = hàng "Quản lý theo lô" + `VSwitch` · khe 12 · hàng "Bắt buộc hạn dùng" (`textSecondary` khi khoá hoặc chưa bật lô) · [khoá: khe 8 + "Đã có biến động kho, không đổi được." `bodySmall` `warning`]; [`text_profile_form_error` như hiện tại]. Tiêu đề "Hồ sơ sản phẩm", phụ = tên sản phẩm. iPhone giữ trang hiện tại (không tên sản phẩm) | `sub.js:50-59`; ảnh `proto-profile__*` |
| Q6 | **Ảnh web** (← `imagesBody`): vùng thả — bọc `DropTarget` (desktop_drop) **chỉ khi `acceptsDrop`** (tham số, mặc định `kIsWeb`; desktop_drop 0.7.1 không có plugin iOS → iPad ngang ≥ 840 sẽ `MissingPluginException`). `acceptsDrop == false` (iPad): dòng đậm "Thêm ảnh từ máy" thay "Kéo thả ảnh vào đây", nút mở `ProductImageAddSheet` (3 nguồn, có camera) — **mặc định Claude chọn**. Khối — `Row` đệm 16 viền đứt 1.5 `borderStrong` bo 12 nền `VColors.neutral50` lề dưới 16: ô 44 bo `VRadius.iconBox` nền `surfaceBrand` icon `cloudUpload` 22 `primary` · khe 16 · [**"Kéo thả ảnh vào đây"** `bodyDefault` w600, "Tối đa 8 ảnh cho mỗi sản phẩm." `bodySmall` w500 `textSecondary`] · `VButton.secondary` "Chọn ảnh từ máy" cao 40 → web: `pickImages(ProductImageSource.gallery)`; đủ 8 hoặc đang tải → mờ `VOpacity.disabled`, không nhận thả, nút tắt. Đang kéo qua → viền `primary` nền `surfaceBrand` (**mặc định Claude chọn** — prototype không vẽ). Lưới 4 cột khe 12, ô vuông viền 1 `borderDefault` bo `VRadius.input` nền `background`; mặc định viền 2 `primary` + nhãn "Mặc định" (pill `primary`, chữ `textInverse` `labelSmall` w600, trái 6 đáy 6); chạm ô → `setPrimaryImage`; nút ✕ 28 tròn nền `neutral900` α .6 icon `close` 16 trắng, trên 4 phải 4, `Semantics(label: 'Xóa ảnh')` → `ProductImageDeleteDialog` (giữ). Đang tải → thêm ô cuối viền đứt `borderStrong` + vòng 36. Dòng cuối (lề trên 12, `spaceBetween`): câu gợi ý (giữ 2 câu hiện có) + "Xem trước ảnh" (`.t2im-link`: cao 36 đệm ngang 8 `bodyDefault` w600 `textBrand`, hover `successBg`) khi có ảnh. Tiêu đề "Ảnh sản phẩm", phụ tên. iPhone giữ trang hiện tại | `pcc-web.js:164-174`, `t2.css:868-886`; ảnh `proto-images__*-1280` |
| Q7 | **Nút ✕ ảnh web hiện khi**: rê chuột lên ô **hoặc** nút có focus bàn phím **hoặc** máy không có chuột (`RendererBinding.instance.mouseTracker.mouseIsConnected == false`, ví dụ iPad ngang ≥ 840; ô nghe `mouseTracker` (ChangeNotifier) để cắm / rút chuột thì vẽ lại) — **mặc định Claude chọn**; prototype chỉ hover (`t2.css:881-882`) thì màn cảm ứng không xoá được ảnh | Review Focus 3 |
| Q8 | **Thả tệp / chọn tệp**: `ProductImagesMaintenanceCubit.addFiles(List<XFile> files)` (công khai, `_uploadPickedFiles` gọi qua nó). **`XFile` của image_picker, file_picker (`result.xFiles`) và desktop_drop chuyển nguyên vào `addFiles`** — bỏ cách hiện tại lấy `path` rồi dựng lại `XFile(p)` (cubit dòng 222-247): trên web `path` là `blob:…` không tên, không đuôi ⇒ lọc theo đuôi sẽ bỏ hết ảnh, và `contentTypeForFileName` rơi về `image/jpeg` cho cả PNG / WebP. Lọc và suy content-type theo `XFile.mimeType` nếu thuộc `{image/jpeg, image/png, image/webp}`, không thì theo đuôi của `XFile.name` (rỗng → đuôi của `path`); `_uploadPickedFiles` dùng cùng content-type đó. Bỏ tệp có loại ngoài `{jpg, jpeg, png, webp}` (máy chủ chỉ nhận `image/jpeg`, `image/png`, `image/webp`: `20260709010_catalog_product_profile_maintenance.sql:587`); còn lại lấy tối đa `8 - images.length`. Có tệp bị bỏ vì sai đuôi → `failure` "Chỉ nhận ảnh JPG, PNG hoặc WebP." (**mặc định Claude chọn**); có tệp bị bỏ vì vượt 8 → "Chỉ được tải lên tối đa 8 ảnh." (câu có sẵn). Mỗi lần thả chỉ một toast | BR-04 |
| Q9 | **Sửa kèm — chọn tệp hỏng trên web**: `FilePickerResult.paths` ném `UnsupportedError` trên web (`file_picker-11.0.2/lib/src/api/file_picker_result.dart:22-28`) → rơi vào "Không mở được trình chọn ảnh.". Đổi `FilePicker.pickFiles(…, withData: kIsWeb)` + `result.xFiles` ở `product_images_maintenance_cubit.dart` **và** `product_guided_create_cubit.dart:230-236` (cùng lỗi; màn tạo là F5 nhưng sửa một chỗ hai dòng). Web hộp thoại Ảnh dùng `gallery` (image_picker chạy trên web). **Kèm**: `allowedExtensions` của cả hai bỏ `heic` — `contentTypeForFileName` (`presentation/services/product_image_upload_client.dart:44-53`) đổi `.heic` thành `image/jpeg`, `request_product_maintenance_image_upload` nhận ⇒ tệp HEIC lưu dưới nhãn JPEG, trình duyệt (trừ Safari) không hiện được → ảnh hỏng | Thấy khi viết plan; lý do sửa ở review 2026-12-08 |
| Q10 | **Sửa kèm — lưu khi đang tải ảnh**: nút lưu tắt khi `status == uploading` (cả 2 khuôn). Hiện bấm "Lưu" giữa lúc vòng lặp tải còn chạy → gửi danh sách thiếu ảnh, ảnh tải xong sau đó bị bỏ | Thấy khi viết plan |
| Q11 | **Ghi chú web** (← `noteFields`): "Ghi chú riêng cho chính bạn. Không hiển thị cho khách hàng." `bodyDefault` w500 `textSecondary` · khe 16 · `VTextArea` 6 dòng, `maxLength: 500` (bộ đếm của `VTextArea`), gợi ý giữ. Tiêu đề "Ghi chú", phụ tên. iPhone giữ `Scaffold` + `VAppBar` ‹ hiện tại | `sub.js:117`; ảnh `proto-note__*` |
| Q12 | **Nhóm bổ sung web** (← `customFieldInputs` + nhánh `custom-fields` của `main.js`): tiêu đề = tên nhóm, phụ = tên sản phẩm; mỗi trường `ProductCustomFieldInputWidget(bottomGap: 16)` (thêm tham số `double bottomGap = 24`, `.t2fd-cf`); đang tải → tiêu đề "Trường thông tin", thân `SizedBox(height 160, Center(vòng 36))`, không chân; mọi trường tắt hoặc nhóm không có trường → không chân. Không có trường → "Không có trường thông tin nào được cấu hình." canh giữa đệm 24 (giữ chữ). Lỗi giá trị (`custom_field_value_validation`) dưới từng ô, không toast (giữ). iPhone giữ trang hiện tại | `sub.js:134-146`, `main.js` nhánh `custom-fields`; ảnh `proto-custom-fields__*` |
| Q13 | **Sửa kèm — nhóm bổ sung tải lỗi**: hiện lỗi tải emit `Loaded` với nhóm rỗng tên `''` → trang trống tiêu đề + "Không có trường thông tin nào được cấu hình." + toast, không thử lại. Thêm `ProductCustomFieldGroupEditError(String message)`; `loadGroup` lỗi / không thấy nhóm ("Nhóm thông tin không tồn tại") → `Error`. Thân (cả 2 khuôn, tiêu đề "Trường thông tin"): câu `bodyDefault` w500 `textSecondary` canh giữa · khe 16 · `VButton.secondary` "Thử lại" → `cubit.retry()` (cubit nhớ `productId`, `groupId` của lần `loadGroup` gần nhất và gọi lại); không chân | Như F2 Q14 (lỗi PCC) |
| Q14 | **Sửa kèm — lưu hồ sơ xoá ghi chú** (mất dữ liệu): `update_product_profile` ghi `note = nullif(btrim(coalesce(p_note,'')),'')` và `description` tương tự (`20260717005_…:466-472`); `ProductProfileMaintenanceCubit.submit` gửi `description: null, note: null` ⇒ **mỗi lần lưu hồ sơ ghi chú bị xoá**. Cubit nhận thêm `String? initialNote`, `String? initialDescription`, `int? expectedVersion` và gửi nguyên `note`, `description` cũ | RPC giữ ngữ nghĩa (null = xoá trắng, TH-02 US-03.2 AC-02) |
| Q15 | **Sửa kèm — lưu ghi chú đè hồ sơ**: `ProductNoteEditPage._submit` gọi thẳng `GetIt<ProductRepository>` (sai luồng Page → Cubit → Repository), gửi tên / tên thương mại / SKU / barcode của **dòng danh sách** (cũ nếu vừa sửa hồ sơ ở nơi khác), `description: null`, `expectedVersion: null`. Mới `ProductNoteEditCubit` (`logic/product_note_edit_cubit.dart`) gửi đủ trường từ `ProductListItemModel` dựng từ PCC + `expectedVersion` | AGENTS.md "Luồng"; TH-02 US-03.4 |
| Q16 | **Snapshot từ PCC**: `ProductListItemModel` thêm `String? description`, `int? version` (+ `copyWith`); `CatalogUiMapper.listItemFromControlCenter` chép `description`, `version` (`ProductProfileSummaryDto.version` do F2 Q21 thêm; `ProductProfileSummaryDto.description` đã có). `ProductPccActions.openProfile/openImages/openNote` đẩy `extra: CatalogUiMapper.listItemFromControlCenter(cc, base: product)` (thay `_productFromProfile`, hàm cũ thiếu `notes` + `tracking*`); `ProductNoteEditRouteArgs(product: <snapshot>, currentNote: cc.profile.note)` giữ chữ ký. **`ProductPccActions.openChecklist`** (F2, thay `_openChecklist` cũ đang truyền `product.copyWith(baseUnit: …)` = dòng danh sách, không `version`) truyền `ProductReadinessChecklistRouteArgs(product: listItemFromControlCenter(cc, base: product), …)` từ PCC vừa tải lại ⇒ checklist → "Quản lý ảnh" mang `version` (review 2026-12-08). Chỉ PCC và checklist mở 4 màn này (`rg` 2026-12-08) | Một nguồn cho cả 3 màn |
| Q17 | **Sửa kèm — `version`** (TH-02 US-03.2 FR-03, US-03.3 FR-05): Hồ sơ, Ghi chú, Ảnh gửi `expectedVersion: product.version`. `stale_product_version` → toast danger "Sản phẩm đã được cập nhật ở nơi khác. Vui lòng tải lại." (câu có sẵn qua `catalogErrorMessage`), ở lại màn. Về PCC thì F2 tự tải lại | Đang gửi `null` |
| Q18 | **Sửa kèm — câu lỗi hồ sơ theo TH-02 6.4**: tên trống → "Tên nội bộ không được bỏ trống" (đang "Tên sản phẩm là bắt buộc"); SKU trùng → `SKU "<mã đã chuẩn hoá>" đã được sử dụng` (đang "Mã SKU đã được sử dụng"); barcode trùng → `Barcode "<mã>" đã được sử dụng`. `<mã>` = giá trị đã `trim()` (SKU in hoa như `_normalize_product_sku`) | TH-02 `:2042-2044`, prototype `profileState('sku-error')` |
| Q19 | Trùng SKU / barcode **chỉ báo dưới ô** (không toast) — giữ Flutter; prototype ca `sku-error` vẽ thêm toast (README điểm 68 "báo hai lần") — **lệch có chủ đích** | Tránh trùng câu |
| Q20 | **SP-08 hỏi khi rời** (CHECKLIST SP-08 "hỏi khi rời"; README điểm 74) — **chỉ SP-08**; Hồ sơ / Ghi chú / Ảnh **không hỏi** (TH-02 US-03.2 FR-04, KI-23). Cách làm: (a) `PopScope(canPop: !hasChanges \|\| _leaving, onPopInvokedWithResult: (didPop, _) async { if (didPop) return; if (await _confirmLeave()) { _leaving = true; if (mounted) context.pop(); } })` — chặn ×, "Huỷ", ←, nền mờ, Esc, vuốt iOS; nút ×, "Huỷ", ← gọi `Navigator.of(context).maybePop()` (không `context.pop()` — bỏ qua `PopScope`); (b) Back trình duyệt (`router.go(base)`, không qua `PopScope`): `GoRoute.onExit: ProductLeaveGuard.onExit` (2 route `custom-fields/edit`); trang `register` hàm `_confirmLeave` ở `initState`, `unregister` ở `dispose`; `_confirmLeave` = `!hasChanges \|\| _leaving` → `true`; ngược lại `UnsavedChangesConfirmSheet.show(context)`. **Chống hỏi chồng** (review 2026-12-08): `_confirmLeave` giữ `Future<bool>? _asking`; đang hỏi (vd. hộp mở do × / Esc rồi bấm Back trình duyệt → `onExit` gọi lần hai) thì trả lại chính `_asking`, xong thì `_asking = null`. Nút × và nền mờ đi qua `maybePop` theo Q3. Lưu thành công → `_leaving = true` trước `pop`. Lưu ý: Back trình duyệt thật + "Ở lại" — go_router không đổi trang nhưng thanh địa chỉ đã lùi về PCC (test `router.go` không thấy) → Kiểm tay; lệch thì ghi giới hạn đã biết ở Kết quả hoặc gọi `GoRouter.of(context).restore(routerDelegate.currentConfiguration)` khi "Ở lại" | **Mặc định Claude chọn** — TH-02 US-03.5 không ghi; ca prototype mới `custom-fields__leave` |
| Q21 | `UnsavedChangesConfirmSheet.show` rẽ `isWideLayout`: rộng → `showDialog(builder: VSheetDialog(title: 'Thoát mà không lưu?', child: …))`, hẹp → `showVBottomSheet(title, child)` (bỏ `showVAdaptiveSheet`, đổi ở 1024 → cửa sổ 840–1023 ra sheet đáy dưới hộp thoại). Cài đặt (SP-16, SP-17) dùng chung — đổi theo, F6 không phải sửa | Như F2 Q17 |
| Q22 | `ProductLeaveGuard` (`presentation/routing/product_leave_guard.dart`): `static void register(Future<bool> Function() confirm)`, `static void unregister(Future<bool> Function() confirm)` (chỉ gỡ nếu đúng hàm đang giữ), `static FutureOr<bool> onExit(BuildContext context, GoRouterState state)` → hàm đang giữ hoặc `true`. Một màn SP-08 mở một lúc | `onExit` chỉ nhận context của navigator, không đọc được cubit |
| Q23 | Lưu thành công: toast (giữ chữ) rồi `pop` (giữ); web toast mặc định của `VToast` (góc phải dưới, trên hộp thoại — prototype `toast(…, { bottom: 24, left: width - 460, width: 460 })`) | Giữ hành vi |
| Q24 | Gallery "Xem trước ảnh" giữ `ProductImageGalleryViewer` toàn màn cả web (prototype web không vẽ lại: `main.js` `v.state !== 'gallery'`); hộp xoá ảnh giữ `ProductImageDeleteDialog` (prototype web vẽ chồng lên hộp ảnh) | Prototype |
| Q25 | Sửa prototype 2026-12-07 khi viết plan (web đã chốt — **báo người dùng**): `main.js` nhánh `profile`, `images`, `note`, `custom-fields` dùng `WIDE` (840) thay `DESKTOP` (1024); thêm ca `custom-fields__leave` (`main.js`, `sub.js` `customFieldsState('leave')`, `cases.js`); câu ca `custom-fields/dirty` bỏ "không hỏi". `node --test tests/t2.test.mjs` xanh | Thống nhất 840 (F1, F2 Q28); Q20 |

## Ảnh

Nguồn: `tools/proto-final/` chụp lại 2026-12-07 sau Q25 (`node tools/capture.mjs profile|images|note|custom-fields`, 23 ca × 2 khổ, 0 lỗi); 900 chụp bằng `&w=900`. Cột Flutter: golden Task 6.

| Ca | Proto 390 | Flutter 390 | Proto 1280 | Flutter 1280 |
|---|---|---|---|---|
| profile__default | ![](img/T2-F3/proto-profile__default-390.png) | ![](img/T2-F3/flutter-profile__default-390.png) | ![](img/T2-F3/proto-profile__default-1280.png) | ![](img/T2-F3/flutter-profile__default-1280.png) |
| profile__lot-on | ![](img/T2-F3/proto-profile__lot-on-390.png) | ![](img/T2-F3/flutter-profile__lot-on-390.png) | ![](img/T2-F3/proto-profile__lot-on-1280.png) | ![](img/T2-F3/flutter-profile__lot-on-1280.png) |
| profile__locked | ![](img/T2-F3/proto-profile__locked-390.png) | ![](img/T2-F3/flutter-profile__locked-390.png) | ![](img/T2-F3/proto-profile__locked-1280.png) | ![](img/T2-F3/flutter-profile__locked-1280.png) |
| profile__sku-error | ![](img/T2-F3/proto-profile__sku-error-390.png) | ![](img/T2-F3/flutter-profile__sku-error-390.png) | ![](img/T2-F3/proto-profile__sku-error-1280.png) | ![](img/T2-F3/flutter-profile__sku-error-1280.png) |
| profile__name-error | ![](img/T2-F3/proto-profile__name-error-390.png) | ![](img/T2-F3/flutter-profile__name-error-390.png) | ![](img/T2-F3/proto-profile__name-error-1280.png) | ![](img/T2-F3/flutter-profile__name-error-1280.png) |
| profile__saving | ![](img/T2-F3/proto-profile__saving-390.png) | ![](img/T2-F3/flutter-profile__saving-390.png) | ![](img/T2-F3/proto-profile__saving-1280.png) | ![](img/T2-F3/flutter-profile__saving-1280.png) |
| images__default | ![](img/T2-F3/proto-images__default-390.png) | ![](img/T2-F3/flutter-images__default-390.png) | ![](img/T2-F3/proto-images__default-1280.png) | ![](img/T2-F3/flutter-images__default-1280.png) |
| images__empty | ![](img/T2-F3/proto-images__empty-390.png) | ![](img/T2-F3/flutter-images__empty-390.png) | ![](img/T2-F3/proto-images__empty-1280.png) | ![](img/T2-F3/flutter-images__empty-1280.png) |
| images__uploading | ![](img/T2-F3/proto-images__uploading-390.png) | ![](img/T2-F3/flutter-images__uploading-390.png) | ![](img/T2-F3/proto-images__uploading-1280.png) | ![](img/T2-F3/flutter-images__uploading-1280.png) |
| images__max | ![](img/T2-F3/proto-images__max-390.png) | ![](img/T2-F3/flutter-images__max-390.png) | ![](img/T2-F3/proto-images__max-1280.png) | ![](img/T2-F3/flutter-images__max-1280.png) |
| images__delete-dialog | ![](img/T2-F3/proto-images__delete-dialog-390.png) | ![](img/T2-F3/flutter-images__delete-dialog-390.png) | ![](img/T2-F3/proto-images__delete-dialog-1280.png) | ![](img/T2-F3/flutter-images__delete-dialog-1280.png) |
| images__gallery | ![](img/T2-F3/proto-images__gallery-390.png) | ![](img/T2-F3/flutter-images__gallery-390.png) | ![](img/T2-F3/proto-images__gallery-1280.png) | ![](img/T2-F3/flutter-images__gallery-1280.png) |
| note__default | ![](img/T2-F3/proto-note__default-390.png) | ![](img/T2-F3/flutter-note__default-390.png) | ![](img/T2-F3/proto-note__default-1280.png) | ![](img/T2-F3/flutter-note__default-1280.png) |
| note__empty | ![](img/T2-F3/proto-note__empty-390.png) | ![](img/T2-F3/flutter-note__empty-390.png) | ![](img/T2-F3/proto-note__empty-1280.png) | ![](img/T2-F3/flutter-note__empty-1280.png) |
| note__dirty | ![](img/T2-F3/proto-note__dirty-390.png) | ![](img/T2-F3/flutter-note__dirty-390.png) | ![](img/T2-F3/proto-note__dirty-1280.png) | ![](img/T2-F3/flutter-note__dirty-1280.png) |
| custom-fields__default | ![](img/T2-F3/proto-custom-fields__default-390.png) | ![](img/T2-F3/flutter-custom-fields__default-390.png) | ![](img/T2-F3/proto-custom-fields__default-1280.png) | ![](img/T2-F3/flutter-custom-fields__default-1280.png) |
| custom-fields__dirty | ![](img/T2-F3/proto-custom-fields__dirty-390.png) | ![](img/T2-F3/flutter-custom-fields__dirty-390.png) | ![](img/T2-F3/proto-custom-fields__dirty-1280.png) | ![](img/T2-F3/flutter-custom-fields__dirty-1280.png) |
| custom-fields__error | ![](img/T2-F3/proto-custom-fields__error-390.png) | ![](img/T2-F3/flutter-custom-fields__error-390.png) | ![](img/T2-F3/proto-custom-fields__error-1280.png) | ![](img/T2-F3/flutter-custom-fields__error-1280.png) |
| custom-fields__loading | ![](img/T2-F3/proto-custom-fields__loading-390.png) | ![](img/T2-F3/flutter-custom-fields__loading-390.png) | ![](img/T2-F3/proto-custom-fields__loading-1280.png) | ![](img/T2-F3/flutter-custom-fields__loading-1280.png) |
| custom-fields__inactive | ![](img/T2-F3/proto-custom-fields__inactive-390.png) | ![](img/T2-F3/flutter-custom-fields__inactive-390.png) | ![](img/T2-F3/proto-custom-fields__inactive-1280.png) | ![](img/T2-F3/flutter-custom-fields__inactive-1280.png) |
| custom-fields__leave | ![](img/T2-F3/proto-custom-fields__leave-390.png) | ![](img/T2-F3/flutter-custom-fields__leave-390.png) | ![](img/T2-F3/proto-custom-fields__leave-1280.png) | ![](img/T2-F3/flutter-custom-fields__leave-1280.png) |

Bề ngang khác:

| Ca | Prototype | Flutter |
|---|---|---|
| profile__default 900 (hộp thoại trên ngăn đè) | ![](img/T2-F3/proto-profile__default-900.png) | ![](img/T2-F3/flutter-profile__default-900.png) |
| images__default 900 | ![](img/T2-F3/proto-images__default-900.png) | ![](img/T2-F3/flutter-images__default-900.png) |
| custom-fields__dirty 900 | ![](img/T2-F3/proto-custom-fields__dirty-900.png) | ![](img/T2-F3/flutter-custom-fields__dirty-900.png) |

Lệch có chủ đích (ghi khi so ảnh): `profile__sku-error` không toast, câu `SKU "PATE85" đã được sử dụng` dưới ô (Q18, Q19); `profile__name-error` "Tên nội bộ không được bỏ trống" (Q18); `custom-fields__error` — prototype vẽ lỗi bắt buộc + toast, Flutter cho lưu khi thiếu bắt buộc (TH-02 US-03.5 AC-02), lỗi dưới ô chỉ từ `custom_field_value_validation` → golden dùng một lỗi máy chủ ("Giá trị không hợp lệ") cùng vị trí; iPhone `images__*` giữ ô "+ Thêm" / vòng như Flutter; ảnh minh hoạ → ảnh mẫu trong test.

## Code prototype (chép nguyên văn)

### Web — hộp thoại biểu mẫu + thân ảnh — `app/pcc-web.js:148-174`

```js
// ---------------------------------------------------------------- màn con dạng biểu mẫu trên web (chốt Impeccable Live 2026-11-30, SP-05 hồ sơ)
// Hộp thoại 560 trên khu Sản phẩm: đầu "<tiêu đề>" + tên sản phẩm + Đóng; thân cuộn (các nhóm ô cách nhau bằng đường kẻ); chân "Huỷ | <lưu>" canh phải.
export function formDialog({ title, name, groups, save = 'Lưu thay đổi', enabled = true, loading = false, noFoot = false, cls = '' }) {
  const saveBtn = loading
    ? `<button type="button" class="t2-btn t2-btn--primary" aria-busy="true" aria-label="${esc(save)}"><span class="t2-spin"></span></button>`
    : `<button type="button" class="t2-btn t2-btn--primary"${enabled ? '' : ' disabled'}><span>${esc(save)}</span></button>`;
  return `<div class="sh-scrim sh-scrim--dialog"><section class="t2-dialog t2fd${cls ? ` ${cls}` : ''}" role="dialog" aria-modal="true" aria-label="${esc(title)}">
    <div class="t2cl-head"><div><h2>${esc(title)}</h2>${name ? `<p>${esc(name)}</p>` : ''}</div><button type="button" class="t2lc-close" aria-label="Đóng">${icon('close')}</button></div>
    <div class="t2fd-body">${groups.join('<hr class="t2fd-hr">')}</div>
    ${noFoot ? '<i class="t2-gap" style="height:16px"></i>' : `<div class="t2fd-foot"><button type="button" class="t2-btn t2-btn--secondary"><span>Huỷ</span></button>${saveBtn}</div>`}
  </section></div>`;
}

// ---------------------------------------------------------------- SP-06 ảnh trên web (chốt Impeccable Live 2026-11-30): thân của formDialog
// Vùng kéo thả (chữ như hộp "Thêm ảnh sản phẩm" web) ở trên, lưới 4 cột ở dưới (ảnh mặc định viền xanh + nhãn; rê chuột hiện ✕),
// đang tải lên → thêm ô vòng tải cuối lưới; đủ 8 ảnh → vùng kéo thả mờ, câu gợi ý đổi sang "Đã đạt tối đa 8 ảnh." chữ vàng đậm.
export function imagesBody(s) {
  const full = s.images.length >= 8;
  const tile = (im) => `<span class="t2im-tile${im.cover ? ' is-cover' : ''}"><img src="${photo(im.hue)}" alt="">${im.cover ? '<b class="t2im-tag">Mặc định</b>' : ''}<button type="button" class="t2im-x" aria-label="Xóa ảnh">${icon('close')}</button></span>`;
  const busy = s.uploading ? '<span class="t2im-tile t2im-busy"><span class="t2-spin t2-spin--material"></span></span>' : '';
  const drop = `<label class="t2im-drop${full ? ' is-disabled' : ''}"><span class="t2im-drop__ic">${icon('cloudUpload')}</span><span class="t2im-drop__t"><b>Kéo thả ảnh vào đây</b><small>Tối đa 8 ảnh cho mỗi sản phẩm.</small></span><button type="button" class="t2-btn t2-btn--secondary"${full ? ' disabled' : ''}><span>Chọn ảnh từ máy</span></button></label>`;
  const hint = full
    ? '<p class="t2im-hint"><b class="t2-warn-b">Đã đạt tối đa 8 ảnh. </b>Xóa bớt ảnh nếu muốn thêm ảnh mới.</p>'
    : '<p class="t2im-hint">Chạm vào ảnh để đặt làm ảnh mặc định. Tối đa 8 ảnh.</p>';
  const grid = s.images.length || s.uploading ? `<div class="t2im-grid">${s.images.map(tile).join('')}${busy}</div>` : '';
  return `${drop}${grid}<div class="t2im-meta">${hint}${s.images.length ? '<button type="button" class="t2im-link">Xem trước ảnh</button>' : ''}</div>`;
}
```

### Thân dùng chung + trang iPhone — `app/sub.js:28-165`

> Ghi chú 2026-12-07 (viết T2-F4): T2-F4 sửa prototype thêm 3 dòng trước đoạn này (chú thích `unitsSaveEnabled`) và 2 dòng bên trong (`retryBody`) ⇒ trong file hiện tại đoạn dưới nằm ở `sub.js:31-170` (có thêm `retryBody` ở dòng 42-43, xem T2-F4); nội dung chép dưới đây không đổi.

```js
// ---------------------------------------------------------------- chung

/**
 * ProductFormBottomBar: nền surface, gạch trên borderDefault, đệm 16, SafeArea; "Huỷ" (secondary) | khe 16 | nút lưu (primary).
 * Đặt trong VPageScaffold.bottomBar (đã có gạch + SafeArea riêng) → web thấy hai gạch: gạch của bottomBar hết bề ngang + gạch của thanh trong cột 720.
 */
export const formBar = ({ save = 'Lưu thay đổi', enabled = true, loading = false, cancelDisabled = false, safe = false } = {}) => `<div class="t2-formbar${safe ? ' t2-formbar--safe' : ''}"><div class="t2-btnrow16">${button('Huỷ', { variant: 'secondary', full: true, disabled: cancelDisabled })}${button(save, { full: true, loading, disabled: !enabled })}</div></div>`;

const page = (v, { title, subtitle = '', body, bottomBar = '', leading = back(), plainBack = false }) => scaffold({
  appbar: appBar(title, { subtitle, leading: plainBack ? '' : leading, back: plainBack }), body, bottomBar, placeWidth: v.width, windowWidth: v.width,
});
const withToast = (html, v, t) => (t ? `<div class="t2-area">${html}${toast(t[0], '', t[1], { bottom: 14 + (v.device === 'iphone' ? 34 : 0) + (t[2] || 0) })}</div>` : html);
const vtext = (label, { value = '', hint = '', required = false, error = null } = {}) => field({ label, required, error, control: input({ value, hint, invalid: !!error }) });

// ---------------------------------------------------------------- SP-05 hồ sơ

/**
 * VPageScaffold("Hồ sơ sản phẩm", leading arrowBack, không subtitle). Thân cuộn đệm 16: 4 VTextField (khe 16; SKU | Barcode chia đôi khe 16),
 * khe 16, hàng "Quản lý theo lô" + VSwitch, khe 12, hàng "Bắt buộc hạn dùng" + VSwitch; [khóa: khe 8 + "Đã có biến động kho, không đổi được." bodySmall warning].
 * bottomBar: ProductFormBottomBar ("Lưu thay đổi" bật khi có đổi).
 */
/** Ô nhập của hồ sơ (dùng chung trang iPhone và hộp thoại web): [nhóm nhận diện, nhóm theo lô]. */
export function profileFields(s) {
  const lot = s.lot;
  const ident = `${vtext('Tên nội bộ', { value: s.name, hint: 'Tên nội bộ', required: true, error: s.nameError })}${gap(16)}
    ${vtext('Tên thương mại', { value: s.trade, hint: 'Tên hiển thị cho khách' })}${gap(16)}
    <div class="t2-row2 t2-row2--16 t2-row2--start">${vtext('SKU', { value: s.sku, hint: 'Mã SKU', error: s.skuError })}${vtext('Barcode', { value: s.barcode, hint: 'Mã vạch' })}</div>`;
  const lots = `<div class="t2-swrow"><span>Quản lý theo lô</span>${vswitch(lot, { disabled: s.locked })}</div>${gap(12)}
    <div class="t2-swrow${!s.locked && lot ? '' : ' is-muted'}"><span>Bắt buộc hạn dùng</span>${vswitch(s.expiry, { disabled: s.locked || !lot })}</div>
    ${s.locked ? `${gap(8)}<p class="t2-small t2-small--warn">Đã có biến động kho, không đổi được.</p>` : ''}`;
  return [ident, lots];
}

export function profilePage(s, v) {
  const [ident, lots] = profileFields(s);
  const body = `<div class="t2-subscroll">
    ${ident}${gap(16)}
    ${lots}
  </div>`;
  return withToast(page(v, { title: 'Hồ sơ sản phẩm', body, bottomBar: formBar({ enabled: !!s.dirty, loading: s.saving }) }), v, s.toast);
}
export function profileState(k) {
  const base = { name: PRODUCT, trade: 'Amoxi-Vet 500', sku: 'AMX500', barcode: '8936012345678', lot: false, expiry: false, locked: false, dirty: false };
  return {
    default: base, 'lot-on': { ...base, lot: true, expiry: true, dirty: true }, locked: { ...base, lot: true, locked: true },
    'sku-error': { ...base, sku: 'PATE85', skuError: 'SKU "PATE85" đã được sử dụng', dirty: true, toast: ['danger', 'SKU "PATE85" đã được sử dụng'] },
    'name-error': { ...base, name: '', nameError: 'Tên nội bộ không được bỏ trống', dirty: true },
    saving: { ...base, trade: 'Amoxi-Vet 500 (hộp 10 vỉ)', dirty: true, saving: true },
  }[k];
}

// ---------------------------------------------------------------- SP-06 ảnh

/** Lưới 3 cột như bước ảnh của màn tạo; ô "Thêm" lúc đang tải lên → vòng Material giữa ô. "Xem trước ảnh" (màn tạo ghi "Xem gallery"). */
export function imagesPage(s, v) {
  const tile = (im) => `<span class="t2-imgtile${im.cover ? ' is-cover' : ''}"><img src="${photo(im.hue)}" alt="">${im.cover ? '<b class="t2-imgtile__tag">Mặc định</b>' : ''}<span class="t2-imgtile__x">${icon('close')}</span></span>`;
  const can = s.images.length < 8;
  const add = can ? `<span class="t2-imgtile t2-imgtile--add">${s.uploading ? '<span class="t2-spin t2-spin--material"></span>' : `${icon('plus')}${gap(4)}<b>Thêm</b>`}</span>` : '';
  const hint = can ? '<p class="t2-small">Chạm vào ảnh để đặt làm ảnh mặc định. Tối đa 8 ảnh.</p>' : '<p class="t2-small"><b class="t2-warn-b">Đã đạt tối đa 8 ảnh. </b>Xóa bớt ảnh nếu muốn thêm ảnh mới.</p>';
  const body = `<div class="t2-subscroll"><div class="t2-imggrid">${s.images.map(tile).join('')}${add}</div>${s.images.length ? `${gap(16)}<button type="button" class="t2-linkbold">Xem trước ảnh</button>` : ''}${gap(16)}${hint}</div>`;
  return withToast(page(v, { title: 'Ảnh sản phẩm', body, bottomBar: formBar({ enabled: !!s.dirty }) }), v, s.toast);
}
const IMGS = [{ hue: 32, cover: true }, { hue: 160 }, { hue: 280 }];
export function imagesState(k) {
  return {
    default: { images: IMGS }, empty: { images: [] }, uploading: { images: IMGS, uploading: true, dirty: true },
    max: { images: [32, 160, 280, 200, 12, 50, 120, 300].map((hue, i) => ({ hue, cover: i === 0 })) },
    'delete-dialog': { images: IMGS }, gallery: { images: IMGS },
  }[k];
}

/** ProductImageDeleteDialog: Dialog Material (cả iPhone), bo 16, đệm 24; vòng dangerBg đệm 12 + delete_outline 32; tiêu đề H4 bold giữa; câu giữa; "Hủy" | "Xóa ảnh" đỏ. */
export const imageDeleteDialog = () => `<div class="sh-scrim sh-scrim--dialog"><section class="t2-mdialog" role="dialog" aria-modal="true" aria-label="Xóa ảnh sản phẩm?">
  <span class="t2-mdialog__ic">${icon('trash')}</span>${gap(16)}<h2 class="t2-mdialog__title">Xóa ảnh sản phẩm?</h2>${gap(8)}
  <p class="t2-mdialog__text">Ảnh này sẽ bị xóa vĩnh viễn. Nếu đây là ảnh mặc định, hệ thống sẽ chọn ảnh còn lại đầu tiên làm ảnh mặc định.</p>${gap(24)}
  <div class="t2-btnrow16">${button('Hủy', { variant: 'secondary', full: true })}${button('Xóa ảnh', { full: true, tone: 'danger' })}</div></section></div>`;

/** ProductImageGalleryViewer: Scaffold nền textPrimary, AppBar Material (← trắng, "Gallery ảnh" H4, "1/3"); ảnh contain; đáy chuyển màu: "Mặc định" pill, "Vuốt để xem ảnh khác", "Đóng" viền đầy ngang. */
export const galleryPage = (v) => `<div class="t2-gallery"><header class="t2-gallery__bar"><span class="t2-gallery__back">${icon('arrowLeft')}</span><b>Gallery ảnh</b><span>1/3</span></header>
  <div class="t2-gallery__img"><img src="${photo(32)}" alt=""></div>
  <div class="t2-gallery__foot${v.device === 'iphone' ? ' is-safe' : ''}"><b class="t2-gallery__pill">Mặc định</b><span>Vuốt để xem ảnh khác</span>${gap(16)}${button('Đóng', { variant: 'secondary', full: true })}</div></div>`;

// ---------------------------------------------------------------- SP-07 ghi chú

/**
 * Scaffold thường (không VPageScaffold) + VAppBar(‹, "Ghi chú", subtitle tên) → web **không giới hạn cột 720**: ô ghi chú và chân kéo hết 1280.
 * Thân ListView đệm 16: câu bodyDefault textSecondary, khe 16, ô 6 dòng + bộ đếm /500. bottomNavigationBar = ProductFormBottomBar (SafeArea).
 */
/** Thân ghi chú (dùng chung trang iPhone và hộp thoại web): câu giới thiệu + ô nhập có bộ đếm. */
export const noteFields = (s) => `<p class="t2-body2">Ghi chú riêng cho chính bạn. Không hiển thị cho khách hàng.</p>${gap(16)}${textAreaCounter({ value: s.note, hint: 'Ví dụ: Hàng nhập từ NCC A, khách hay hỏi tên cũ ABC...', lines: 6, max: 500 })}`;

export function notePage(s, v) {
  const body = `<div class="t2-subscroll">${noteFields(s)}</div>`;
  const html = `<div class="t2-page">${appBar('Ghi chú', { subtitle: PRODUCT, back: true })}<div class="t2-body">${body}</div>${formBar({ enabled: !!s.dirty, safe: true })}</div>`;
  return withToast(html, v, s.toast);
}
export const noteState = (k) => ({ default: { note: 'Hàng nhập từ NCC Thú y Sài Gòn.' }, empty: { note: '' }, dirty: { note: 'Hàng nhập từ NCC Thú y Sài Gòn. Khách hay hỏi tên cũ "Amoxi 500".', dirty: true } }[k]);

// ---------------------------------------------------------------- SP-08 nhập nhóm thông tin bổ sung

/**
 * VPageScaffold(tiêu đề = tên nhóm, subtitle tên sản phẩm, leading arrowBack). ListView đệm 16: một khung (surface, bo 12, viền borderDefault,
 * đệm trên/trái/phải 16, **không đệm dưới** — ô cuối có đệm dưới 24 của ProductCustomFieldInputWidget). Đang tải: tiêu đề "Trường thông tin", nút ‹, vòng Material.
 * Mọi trường đã tắt → không có chân lưu (và ô mờ). T2-F3 (2026-12-07): đã sửa mà rời → sheet "Thoát mà không lưu?" (ca leave).
 */
/** Ô nhập của nhóm thông tin bổ sung (dùng chung trang iPhone và hộp thoại web): mỗi trường một .t2-cfinput. */
export function customFieldInputs(s) {
  const err = s.errors || {};
  const one = (f) => {
    const val = s.values[f.name];
    let ctl;
    if (f.type === 'singleSelect') ctl = field({ label: f.name, required: f.required, error: err[f.name], control: select({ value: val, hint: '— Chọn —' }) });
    else if (f.type === 'boolean') ctl = vswitch(!!val, { label: f.name + (f.required ? ' *' : ''), disabled: s.inactive });
    else if (f.type === 'date') ctl = field({ label: f.name, required: f.required, control: `<span class="t2-date">${icon('calendar')}<span>${esc(val || 'Chọn ngày')}</span></span>` });
    else ctl = vtext(f.name, { value: val || '', required: f.required, error: err[f.name] });
    return `<div class="t2-cfinput${s.inactive ? ' is-disabled' : ''}">${ctl}</div>`;
  };
  return s.fields.map(one);
}

export function customFieldsPage(s, v) {
  if (s.loading) return page(v, { title: 'Trường thông tin', body: '<div class="t2-center"><span class="t2-spin t2-spin--material"></span></div>', plainBack: true });
  const body = `<div class="t2-subscroll"><div class="t2-cfbox">${customFieldInputs(s).join('')}</div></div>`;
  return withToast(page(v, { title: s.group, subtitle: PRODUCT, body, bottomBar: s.inactive ? '' : formBar({ enabled: !!s.dirty }) }), v, s.toast);
}
const CF = [
  { name: 'Dạng bào chế', type: 'singleSelect', required: true }, { name: 'Hàm lượng (mg)', type: 'number' },
  { name: 'Kê đơn', type: 'boolean' }, { name: 'Ngày được cấp phép', type: 'date' },
];
export function customFieldsState(k) {
  const base = { group: 'Thông tin dược', fields: CF, values: { 'Dạng bào chế': 'Viên nén', 'Hàm lượng (mg)': '500', 'Kê đơn': true, 'Ngày được cấp phép': '12/03/2025' } };
  return {
    default: base, dirty: { ...base, values: { ...base.values, 'Hàm lượng (mg)': '250' }, dirty: true },
    error: { ...base, values: { 'Hàm lượng (mg)': '500' }, errors: { 'Dạng bào chế': 'Trường này là bắt buộc' }, dirty: true, toast: ['danger', 'Vui lòng điền đầy đủ các trường bắt buộc.'] },
    loading: { loading: true }, inactive: { ...base, inactive: true },
    leave: { ...base, values: { ...base.values, 'Hàm lượng (mg)': '250' }, dirty: true },
  }[k];
}
```

### Ghép trong `app/main.js:153-196` (sau Q25)

```js
  } else if (v.screen === 'profile' && v.width >= WIDE) {
    // T2-F3 (2026-12-07): hộp thoại từ 840 (isWideLayout) như khu Sản phẩm — trước đây 1024.
    // Web (chốt Live 2026-11-30): hồ sơ là hộp thoại 560 trên khu Sản phẩm; toast ở góc phải dưới, trên hộp thoại.
    const s = profileState(v.state);
    const p = PCC.sp1;
    ({ page } = productArea(v, { ...listState('loaded'), selectedId: p.id }, { webDetail: (t) => pccPane({ p }, t), detail: () => '' }));
    const t = s.toast ? toast(s.toast[0], '', s.toast[1], { bottom: 24, left: v.width - 460, width: 460 }) : '';
    overlay = `${formDialog({ title: 'Hồ sơ sản phẩm', name: p.name, groups: profileFields(s), enabled: !!s.dirty, loading: s.saving })}${t}`;
    return renderShell({ device: v.device, width: v.width, height: v.height, location: `/products/items/${p.id}`, orgName: 'Mosaic Retail Demo', overlay }, page);
  } else if (v.screen === 'profile') page = profilePage(profileState(v.state), v);
  else if (v.screen === 'images' && v.width >= WIDE && v.state !== 'gallery') {
    // Web (chốt Live 2026-11-30): hộp thoại 560 trên khu Sản phẩm, vùng kéo thả + lưới ảnh; hộp xoá ảnh chồng lên trên.
    const s = imagesState(v.state);
    const p = PCC.sp1;
    ({ page } = productArea(v, { ...listState('loaded'), selectedId: p.id }, { webDetail: (t) => pccPane({ p }, t), detail: () => '' }));
    overlay = `${formDialog({ title: 'Ảnh sản phẩm', name: p.name, groups: [imagesBody(s)], enabled: !!s.dirty })}${v.state === 'delete-dialog' ? imageDeleteDialog() : ''}`;
    return renderShell({ device: v.device, width: v.width, height: v.height, location: `/products/items/${p.id}`, orgName: 'Mosaic Retail Demo', overlay }, page);
  } else if (v.screen === 'images') {
    if (v.state === 'gallery') page = galleryPage(v);
    else page = imagesPage(imagesState(v.state), v);
    if (v.state === 'delete-dialog') overlay = imageDeleteDialog();
  } else if (v.screen === 'note' && v.width >= WIDE) {
    // Web (chốt Live 2026-11-30): ghi chú là hộp thoại 560 trên khu Sản phẩm (formDialog).
    const s = noteState(v.state);
    const p = PCC.sp1;
    ({ page } = productArea(v, { ...listState('loaded'), selectedId: p.id }, { webDetail: (t) => pccPane({ p }, t), detail: () => '' }));
    overlay = formDialog({ title: 'Ghi chú', name: p.name, groups: [noteFields(s)], enabled: !!s.dirty });
    return renderShell({ device: v.device, width: v.width, height: v.height, location: `/products/items/${p.id}`, orgName: 'Mosaic Retail Demo', overlay }, page);
  } else if (v.screen === 'note') page = notePage(noteState(v.state), v);
  else if (v.screen === 'custom-fields' && v.width >= WIDE) {
    // Web (chốt Live 2026-11-30): hộp thoại 560 trên khu Sản phẩm, trường xếp dọc; đang tải → tiêu đề "Trường thông tin" + vòng; mọi trường tắt → không chân.
    const s = customFieldsState(v.state);
    const p = PCC.sp1;
    ({ page } = productArea(v, { ...listState('loaded'), selectedId: p.id }, { webDetail: (t) => pccPane({ p }, t), detail: () => '' }));
    const t = s.toast ? toast(s.toast[0], '', s.toast[1], { bottom: 24, left: v.width - 460, width: 460 }) : '';
    const groups = s.loading ? ['<div class="t2fd-loading"><span class="t2-spin t2-spin--material"></span></div>'] : [`<div class="t2fd-cf">${customFieldInputs(s).join('')}</div>`];
    // T2-F3 (2026-12-07): đã sửa mà đóng / Huỷ / ← → hỏi "Thoát mà không lưu?" (CHECKLIST SP-08 "hỏi khi rời").
    const leave = v.state === 'leave' ? sheet(unsavedSheet(), { title: 'Thoát mà không lưu?' }) : '';
    overlay = `${formDialog({ title: s.loading ? 'Trường thông tin' : s.group, name: p.name, groups, enabled: !!s.dirty, noFoot: s.loading || s.inactive })}${t}${leave}`;
    return renderShell({ device: v.device, width: v.width, height: v.height, location: `/products/items/${p.id}`, orgName: 'Mosaic Retail Demo', overlay }, page);
  } else if (v.screen === 'custom-fields') {
    page = customFieldsPage(customFieldsState(v.state), v);
    if (v.state === 'leave') overlay = sheet(unsavedSheet(), { title: 'Thoát mà không lưu?' });
  }
```

### CSS (`styles/t2.css`)

```css
/* 24 */
.t2-center { flex: 1; display: grid; place-items: center; }
/* 26 */
.t2-body2 { margin: 0; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 500; color: var(--c45-v2-text-secondary); }
/* 189 */
.t2-dialog { position: relative; width: 100%; max-width: 480px; max-height: 85%; display: flex; flex-direction: column; background: var(--c45-v2-surface-default); border-radius: var(--c45-v2-radius-sheet); box-shadow: var(--c45-v2-elevation-e4); }
/* 268 */
.t2-btnrow16 { display: grid; grid-template-columns: 1fr 1fr; gap: var(--c45-v2-space-4); }
/* 284-286 */
.t2-row2 { display: grid; grid-template-columns: 1fr 1fr; gap: var(--c45-v2-space-3); align-items: center; }
.t2-row2--start { align-items: start; }
.t2-row2--16 { gap: var(--c45-v2-space-4); }
/* 316-335 */
.t2-cfinput { padding-bottom: 24px; }
.t2-date { display: flex; align-items: center; gap: 8px; height: 44px; padding: 0 12px; border: 1px solid var(--c45-v2-border-input); border-radius: var(--c45-v2-radius-input); background: var(--c45-v2-surface-default); font-size: var(--sh-fs-md); line-height: 22px; font-weight: 500; color: var(--c45-v2-text-muted); }
.t2-date .icon { font-size: 20px; color: var(--c45-v2-text-secondary); }
.t2-linkbold { align-self: flex-start; padding: 0; border: 0; background: transparent; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 700; color: var(--c45-v2-action-primary-default); cursor: pointer; }
.t2-warn-b { font-weight: 700; color: var(--c45-v2-text-warning); }
.t2-imggrid { display: grid; grid-template-columns: repeat(3, 1fr); gap: 12px; }
.t2-imgtile { position: relative; aspect-ratio: 1; overflow: hidden; border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-card); padding: 1px; }
.t2-imgtile img { display: block; width: 100%; height: 100%; object-fit: cover; border-radius: 11px; }
.t2-imgtile.is-cover { padding: 0; border: 2px solid var(--c45-v2-action-primary-default); }
.t2-imgtile.is-cover img { border-radius: 10px; }
.t2-imgtile.is-failed { border-color: var(--c45-v2-text-danger); }
.t2-imgtile--add { display: flex; flex-direction: column; align-items: center; justify-content: center; background: var(--c45-v2-surface-default); color: var(--c45-v2-text-secondary); font-size: 24px; cursor: pointer; }
.t2-imgtile--add b { font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; }
.t2-imgtile__over { position: absolute; inset: 0; display: flex; flex-direction: column; align-items: center; justify-content: center; gap: 4px; background: rgb(255 255 255 / .8); font-size: 24px; color: var(--c45-v2-text-danger); }
.t2-imgtile__over b { font-size: 10px; line-height: 15px; font-weight: 500; text-align: center; }
.t2-imgtile__over .is-primary { color: var(--c45-v2-action-primary-default); }
.t2-imgtile__over .is-danger { color: var(--c45-v2-text-danger); }
.t2-spin24 { width: 24px; height: 24px; border-radius: 50%; border: 2.5px solid transparent; border-top-color: var(--c45-v2-action-primary-default); border-right-color: var(--c45-v2-action-primary-default); animation: t2-spin .8s linear infinite; }
.t2-imgtile__tag { position: absolute; top: 0; left: 0; padding: 3px 6px; border-bottom-right-radius: 12px; background: var(--c45-v2-action-primary-default); font-size: 10px; line-height: 15px; font-weight: 700; color: var(--c45-v2-surface-default); }
.t2-imgtile__x { position: absolute; top: 4px; right: 4px; display: grid; place-items: center; width: 24px; height: 24px; border-radius: 50%; background: var(--c45-v2-surface-default); font-size: 14px; color: var(--c45-v2-text-secondary); }
/* 343 */
.t2-row2 > * { min-width: 0; }
/* 417-424 */
.t2-subscroll { flex: 1; min-height: 0; overflow-y: auto; display: flex; flex-direction: column; padding: 16px; }
.t2-formbar { flex: 0 0 auto; padding: 16px; background: var(--c45-v2-surface-default); border-top: 1px solid var(--c45-v2-border-default); }
.sh-app[data-device="iphone"] .t2-formbar--safe { padding-bottom: 50px; }
/* VPageScaffold.bottomBar đã có SafeArea → thanh trong không cộng 34 */
.sh-app[data-device="iphone"] .t2-bottombar .t2-formbar { padding-bottom: 16px; }
.t2-swrow { display: flex; align-items: center; justify-content: space-between; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 500; color: var(--c45-v2-text-primary); }
.t2-swrow.is-muted > span:first-child { color: var(--c45-v2-text-secondary); }
.t2-small--warn { color: var(--c45-v2-text-warning); }
/* 487-494 */
.t2-cfbox { padding: 16px 16px 0; border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-card); background: var(--c45-v2-surface-default); }
.t2-cfinput.is-disabled { opacity: var(--c45-v2-opacity-disabled); }
/* Dialog Material (xoá ảnh): bo 16, đệm 24, rộng 280…560 */
.t2-mdialog { display: flex; flex-direction: column; align-items: center; width: calc(100% - 80px); max-width: 560px; min-width: 280px; padding: 24px; border-radius: var(--c45-v2-radius-sheet); background: var(--c45-v2-surface-default); box-shadow: var(--c45-v2-elevation-e4); }
.t2-mdialog .t2-btnrow16 { width: 100%; }
.t2-mdialog__ic { display: grid; place-items: center; padding: 12px; border-radius: 50%; background: var(--c45-v2-surface-danger); color: var(--c45-v2-text-danger); font-size: 32px; }
.t2-mdialog__title { margin: 0; text-align: center; font-size: var(--sh-fs-md); line-height: 20px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t2-mdialog__text { margin: 0; text-align: center; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 500; color: var(--c45-v2-text-secondary); }
/* 785-786 */
.t2lc-close { flex: 0 0 auto; display: grid; place-items: center; width: 40px; height: 40px; margin: -8px -8px 0 0; padding: 0; border: 0; border-radius: var(--c45-v2-radius-button); background: transparent; color: var(--c45-v2-text-secondary); font-size: 20px; cursor: pointer; }
.t2lc-close:hover { background: var(--c45-v2-neutral-150); color: var(--c45-v2-text-primary); }
/* 819-822 */
.t2cl-head { flex: 0 0 auto; display: flex; align-items: flex-start; gap: 12px; padding: 20px 24px 16px; border-bottom: 1px solid var(--c45-v2-border-default); }
.t2cl-head > div { flex: 1; min-width: 0; }
.t2cl-head h2 { margin: 0; font-size: var(--sh-fs-h3); line-height: 26px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t2cl-head p { margin: 2px 0 0; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); }
/* 857-889 */
.t2fd { max-width: 560px; overflow: hidden; }
.t2fd button { font-family: inherit; }
.t2fd :focus-visible { outline: 2px solid var(--c45-v2-focus-ring); outline-offset: 2px; }
.t2fd-body { min-height: 0; overflow-y: auto; padding: 20px 24px 8px; }
.t2fd-hr { margin: 16px 0; border: 0; border-top: 1px solid var(--c45-v2-border-default); }
.t2fd-foot { flex: 0 0 auto; display: flex; justify-content: flex-end; gap: 12px; padding: 16px 24px 24px; }
.t2fd-foot .t2-btn { height: 40px; min-width: 88px; }
.t2fd-foot .t2-btn:disabled { opacity: var(--c45-v2-opacity-disabled); cursor: default; }
.t2fd-foot .t2-btn--primary .t2-spin { color: var(--c45-v2-text-inverse); }

/* SP-06 ảnh web (pcc-web.js imagesBody, chốt Impeccable Live 2026-11-30) */
.t2im-drop { display: flex; align-items: center; gap: 16px; margin-bottom: 16px; padding: 16px; border: 1.5px dashed var(--c45-v2-border-strong); border-radius: var(--c45-v2-radius-card); background: var(--c45-v2-neutral-50); cursor: pointer; }
.t2im-drop.is-disabled { opacity: var(--c45-v2-opacity-disabled); cursor: default; }
.t2im-drop__ic { display: grid; place-items: center; flex: 0 0 44px; width: 44px; height: 44px; border-radius: var(--c45-v2-radius-icon-box); background: var(--c45-v2-surface-brand); color: var(--c45-v2-action-primary-default); font-size: 22px; }
.t2im-drop__t { flex: 1; min-width: 0; display: flex; flex-direction: column; }
.t2im-drop__t b { font-size: var(--sh-fs-md); line-height: 22px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t2im-drop__t small { font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t2im-drop .t2-btn { height: 40px; }
.t2im-grid { display: grid; grid-template-columns: repeat(4, 1fr); gap: 12px; }
.t2im-tile { position: relative; aspect-ratio: 1; padding: 0; overflow: hidden; border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-input); background: var(--c45-v2-surface-canvas); }
.t2im-tile img { display: block; width: 100%; height: 100%; object-fit: cover; }
.t2im-tile.is-cover { border: 2px solid var(--c45-v2-action-primary-default); }
.t2im-busy { display: grid; place-items: center; border-style: dashed; border-color: var(--c45-v2-border-strong); }
.t2im-tag { position: absolute; left: 6px; bottom: 6px; padding: 1px 8px; border-radius: 999px; background: var(--c45-v2-action-primary-default); color: var(--c45-v2-text-inverse); font-size: var(--sh-fs-label-sm); line-height: 16px; font-weight: 600; }
.t2im-x { position: absolute; top: 4px; right: 4px; display: grid; place-items: center; width: 28px; height: 28px; padding: 0; border: 0; border-radius: 999px; background: rgb(14 17 22 / .6); color: var(--c45-v2-text-inverse); font-size: 16px; cursor: pointer; opacity: 0; transition: opacity .12s ease-out; }
.t2im-tile:hover .t2im-x, .t2im-x:focus-visible { opacity: 1; }
.t2im-meta { display: flex; align-items: center; justify-content: space-between; gap: 16px; margin-top: 12px; }
.t2im-hint { margin: 0; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t2im-link { flex: 0 0 auto; height: 36px; padding: 0 8px; border: 0; border-radius: var(--c45-v2-radius-button); background: transparent; font: inherit; font-size: var(--sh-fs-md); font-weight: 600; color: var(--c45-v2-text-brand); cursor: pointer; }
.t2im-link:hover { background: var(--c45-v2-surface-success); }
/* SP-08 nhóm thông tin bổ sung web (formDialog, chốt Live 2026-11-30) */
.t2fd-cf .t2-cfinput { padding-bottom: 16px; }
.t2fd-loading { display: grid; place-items: center; min-height: 160px; }
```

### Token CSS → Flutter (thêm vào bảng T2-F1, T2-F2)

| CSS | Flutter |
|---|---|
| `border-strong`, nét đứt 1.5 | `colors.borderStrong`; viền đứt dùng `DashedBorderContainer` có sẵn (`widgets/dashed_border_container.dart`) nếu nhận độ dày, không thì `CustomPaint` đứt 4/3 như F2 Q16 |
| `neutral-50` | `VColors.neutral50` |
| `surface-canvas` | `colors.background` |
| `radius-input` 8, `radius-icon-box` 12, `radius-card` 12 | `VRadius.input`, `VRadius.iconBox`, `VRadius.card` |
| `text-inverse` | `colors.textInverse` |
| `fs-label-sm` 12 / 16 w600 | `VTypography.labelSmall.copyWith(fontWeight: FontWeight.w600, height: 16 / 12)` |
| `rgb(14 17 22 / .6)` | `VColors.neutral900.withValues(alpha: .6)` `// t2.css:881` |
| `opacity-disabled` | `VOpacity.disabled` |
| `space-4` 16 / `space-3` 12 | `VSpacing.space4` / `VSpacing.space3` |

Icon: `close`, `cloudUpload` (có trong `VIcons`), `calendar`, `trash`→`delete`, `plus`→`add`, `arrowLeft`→`arrowBack`.

### Ánh xạ phần tử → Flutter

| Prototype | Flutter |
|---|---|
| `formDialog` / `.t2fd` + `.t2cl-head` + `.t2lc-close` | `ProductFormDialog` = `ProductRouteDialog(title, subtitle, body, footer)` (đầu F2 Q3; rộng 560 do `ProductSubroutePage(maxWidth: 560)`) |
| `.t2fd-body` | `SingleChildScrollView(padding: EdgeInsets.fromLTRB(24, 20, 24, 8))` + `Column(stretch)` |
| `.t2fd-hr` | `Padding(vertical 16, Divider(height 1, thickness 1, color borderDefault))` |
| `.t2fd-foot` | `ProductFormDialogFooter` (Q3) |
| `vtext` / `field` (`ds.js`) | `VField` + `VFieldLabel(isRequired)` + `VTextField` + `VFieldError` (như trang hiện tại) |
| `.t2-row2.t2-row2--16.t2-row2--start` | `Row(crossAxisAlignment: start, [Expanded, SizedBox(width 16), Expanded])` |
| `.t2-swrow` (+ `.is-muted`) | `Row(spaceBetween, [VText bodyDefault w500 textPrimary \| textSecondary, VSwitch])` |
| `.t2-small.t2-small--warn` | `VText(bodySmall, color: warning)` |
| `.t2im-drop` | `_ImageDropZone` (Q6) trong `DropTarget` |
| `.t2im-grid` / `.t2im-tile` / `.is-cover` / `.t2im-tag` / `.t2im-x` / `.t2im-busy` | `GridView.count(crossAxisCount 4, spacing 12, shrinkWrap)` / `_WebImageTile` (Q6, Q7) / ô tải `_WebUploadingTile` |
| `.t2im-meta` / `.t2im-hint` / `.t2-warn-b` / `.t2im-link` | `Row(spaceBetween)`: `Expanded(RichText 2 câu như trang iPhone)` + `TextButton` tự dựng cao 36 |
| `textAreaCounter` (`ds.js`) | `VTextArea(maxLines 6, maxLength 500, hintText)` |
| `.t2fd-cf .t2-cfinput` | `ProductCustomFieldInputWidget(bottomGap: 16)` |
| `.t2fd-loading` | `SizedBox(height: 160, child: Center(CircularProgressIndicator()))` |
| `sheet(unsavedSheet(), { title: 'Thoát mà không lưu?' })` | `UnsavedChangesConfirmSheet.show` (Q21) |
| `.t2-mdialog` (xoá ảnh) | `ProductImageDeleteDialog` giữ |
| trang iPhone (`profilePage`, `imagesPage`, `notePage`, `customFieldsPage`, `formBar`) | trang Flutter hiện có (`VPageScaffold` / `Scaffold` + `ProductFormBottomBar`) — không vẽ lại |

## Bảng "Đang làm gì"

| Thứ bị thay / xoá | Đang làm gì | Sau khi sửa nằm ở đâu | Test giữ hành vi |
|---|---|---|---|
| 4 route top-level | Trang toàn màn ngoài khung; thiếu `extra` → về PCC | Route con ở navigator gốc (Q1), `ProductSubroutePage`; redirect giữ | có sẵn `catalog_5w_behavior_preservation_test.dart` nhóm "Task 4 - New routes & redirects" (`subScreens`), `w6_profile_maintenance_opens`, `w6_images_maintenance_opens`; F1 `subscreen_full_page_and_back` (đổi kỳ vọng: 1280 → hộp thoại) |
| `ProductProfileMaintenancePage` | Cubit từ `ProductListItemModel`; trùng mã / khoá lô / lỗi chung; thành công toast + `pop` | Giữ cubit + listener; rẽ khuôn (Q4, Q5); gửi đủ trường + version (Q14, Q17); câu lỗi (Q18) | có sẵn `product_profile_maintenance_cubit_test.dart` (đổi câu ở ca 1, `t93_sp05_empty_name_sets_name_error`), `product_profile_maintenance_e2e_test.dart` (đổi câu dòng 99, 113), `product_tracking_fields_test.dart` ca 4, 5 |
| `ProductImagesMaintenancePage` + cubit | Lưới 3 cột, ô "Thêm" mở sheet 3 nguồn, tải lần lượt, xoá có hỏi, đặt mặc định, gallery; lưu `update_product_images` | Giữ iPhone; web hộp thoại (Q6–Q8); `addFiles`; `xFiles` (Q9); khoá lưu khi tải (Q10); version (Q17) | có sẵn `product_images_maintenance_cubit_test.dart` 4 ca, `product_images_maintenance_page_test.dart` 2 ca, e2e `e2e_e07_u01_fr02_*`, `fr04_01` |
| `ProductNoteEditPage` | Gọi repository trực tiếp; gửi profile từ dòng danh sách; toast; `pop(true)` | `ProductNoteEditCubit` (Q15); rẽ khuôn (Q11) | có sẵn `product_note_edit_page_test.dart` 2 ca (H8) |
| `ProductCustomFieldGroupEditPage` + cubit | Tải nhóm; tải lỗi → nhóm rỗng + toast; lưu trường đang bật; lỗi theo ô | Rẽ khuôn (Q12); `Error` + "Thử lại" (Q13); hỏi khi rời (Q20) | có sẵn `product_custom_field_group_edit_cubit_test.dart` (ca `loadGroup failure…` đổi kỳ vọng → `Error`) |
| `_productFromProfile` (đã vào `ProductPccActions` ở F2) | Dựng model cho Hồ sơ / Ảnh, thiếu `notes`, `tracking*` | `CatalogUiMapper.listItemFromControlCenter` (Q16) | Task 1 `snapshot_*` |
| `UnsavedChangesConfirmSheet.show` | `showVAdaptiveSheet` (≥ 1024 hộp thoại) | Rẽ `isWideLayout` (Q21) | có sẵn test thoát của `upsert_custom_field_group_page` / `upsert_custom_field_page` (tìm theo `btn_unsaved_*`) |

## Review Focus

1. **Lưu hồ sơ của sản phẩm có ghi chú "X"** → ghi chú vẫn "X"; lưu ghi chú ngay sau khi sửa SKU ở hồ sơ → SKU mới còn nguyên. Test Task 1 `profile_save_keeps_note`, `note_save_keeps_profile_from_pcc`.
2. **SP-08 đã sửa rồi bấm Back trình duyệt** (`router.go('/products/items/p1')`): hỏi "Thoát mà không lưu?"; "Ở lại" → URL vẫn `/custom-fields/edit`, giá trị còn; "Thoát" → về PCC, không hỏi lần hai; hộp hỏi đang mở mà Back trình duyệt → không hiện hộp thứ hai. Test Task 5 (URL ở đây là URL của router; thanh địa chỉ thật kiểm tay).
3. **iPad ngang / màn cảm ứng ≥ 840 (không chuột)**: ✕ trên ảnh luôn hiện, xoá được. Test Task 4 `x_visible_without_mouse`.
4. **Thả 10 ảnh khi đã có 3** (2 tệp PDF): chỉ 5 ảnh được tải, một toast; bấm "Lưu thay đổi" khi đang tải bị khoá. Test Task 1 `add_files_*`, Task 4 `save_disabled_while_uploading`.
5. **Đang gõ hồ sơ ở 1280 rồi kéo cửa sổ về 700**: chữ đã gõ còn, nút lưu vẫn bật; ngược lại cũng vậy. Test Task 3 `profile_resize_keeps_input`.

---

### Task 0: Test giữ hành vi trên code sau T2-F2

**Files:**
- Create: `apps/erp/test/features/catalog/presentation/t2f3_behavior_preservation_test.dart`

**Interfaces:**
- Consumes: `support/catalog_router_harness.dart` (`appRouter` thật), `support/fake_catalog_backend.dart`, `support/recording_catalog_repositories.dart`. Chỉ tìm theo chữ / `Key` có sẵn — không theo kiểu widget sẽ đổi.

- [ ] **Step 1: Viết ca** (390 × 844, sản phẩm `p1` đủ dữ liệu, có ghi chú, 2 ảnh, nhóm "Thông tin dược"):

```dart
testWidgets('t0_profile_save_toast_and_back', …)       // PCC p1 → 'Hồ sơ sản phẩm' → sửa 'Tên thương mại' → 'Lưu thay đổi' → toast 'Đã cập nhật hồ sơ sản phẩm', URL '/products/items/p1'
testWidgets('t0_profile_save_disabled_until_change', …) // btn_profile_maintenance_save tắt khi mới mở
testWidgets('t0_images_set_primary_and_save', …)       // 'Ảnh sản phẩm' → chạm ảnh 2 → lưu → updateImages: ảnh 2 isPrimary; toast 'Đã cập nhật ảnh sản phẩm'
testWidgets('t0_images_delete_asks', …)                // ✕ ảnh 1 → 'Xóa ảnh sản phẩm?' → 'Xóa ảnh' → còn 1 ảnh
testWidgets('t0_note_save', …)                         // 'Ghi chú' → gõ → btn_note_save → toast 'Đã lưu ghi chú sản phẩm', về PCC
testWidgets('t0_custom_fields_save', …)                // dòng 'Thông tin dược' → đổi 'Hàm lượng (mg)' → lưu → toast 'Lưu thông tin thành công'
testWidgets('t0_custom_fields_validation_under_field', …) // backend ném custom_field_value_validation cho 1 trường → câu dưới ô, không toast
testWidgets('t0_checklist_cta_opens_images', …)        // p3 thiếu ảnh: banner → checklist → 'Quản lý ảnh' → URL kết thúc '/images-maintenance'
```

- [ ] **Step 2: Chạy, xanh trên code sau F2** — `cd apps/erp && flutter test test/features/catalog/presentation/t2f3_behavior_preservation_test.dart`. Ghi tên ca ở Kết quả. Sau Task 5 các ca phải còn xanh (chỉ đổi cách tìm khi chữ đổi theo Quyết định).

### Task 1: Dữ liệu + cubit (snapshot, version, ghi chú, câu lỗi, ảnh, tải lỗi)

**Files:**
- Modify: `apps/erp/lib/features/catalog/presentation/models/product_list_item_model.dart` (`description`, `version`), `presentation/mappers/catalog_ui_mapper.dart` (`listItemFromControlCenter`), `logic/product_profile_maintenance_cubit.dart` (Q14, Q17, Q18), `logic/product_images_maintenance_cubit.dart` (Q8–Q10, Q17), `logic/product_guided_create_cubit.dart:230-236` (Q9), `logic/product_custom_field_group_edit_cubit.dart` + `_state.dart` (Q13)
- Create: `apps/erp/lib/features/catalog/logic/product_note_edit_cubit.dart`
- Test: Modify `test/features/catalog/logic/product_profile_maintenance_cubit_test.dart`, `logic/product_images_maintenance_cubit_test.dart`, `logic/product_custom_field_group_edit_cubit_test.dart`, `presentation/pages/product_profile_maintenance_e2e_test.dart` (câu dòng 99, 113), `presentation/mappers/` (ca mapper); Create `logic/product_note_edit_cubit_test.dart`

**Interfaces:**
- Produces:
  - `ProductListItemModel({…, String? description, int? version})`, `copyWith(description:, version:)`.
  - `ProductProfileMaintenanceCubit({…, String? initialNote, String? initialDescription, int? expectedVersion})`.
  - `enum ProductNoteEditStatus { initial, submitting, success, failure }`; `class ProductNoteEditState { String note; ProductNoteEditStatus status; String? errorMessage; }`; `ProductNoteEditCubit({required ProductRepository productRepository, required String productId, required String productName, String? tradeName, String? sku, String? barcode, String? description, int? expectedVersion, String? initialNote})` (giá trị thuần — logic không import `presentation/`, review R2; trang tách từ `args.product`) — `void noteChanged(String)`, `bool get hasChanges` (so `trim()` như trang cũ), `Future<void> submit()` gửi `productName, commercialName: tradeName, sku, barcode, description, note: <trim, rỗng → null>, expectedVersion`; lỗi → `catalogErrorMessage(e, fallback: 'Không lưu được ghi chú')`.
  - `ProductImagesMaintenanceCubit({…, int? expectedVersion})`; `Future<void> addFiles(List<XFile> files)`; `bool get canSave => hasChanges && status != uploading && status != submitting`.
  - `class ProductCustomFieldGroupEditError extends ProductCustomFieldGroupEditState { final String message; }`; `Future<void> retry()` (gọi lại `loadGroup` với 2 id đã nhớ; chưa từng `loadGroup` → không làm gì).

- [ ] **Step 1: Viết test (đỏ)**

```dart
// product_profile_maintenance_cubit_test.dart (thêm / sửa)
test('profile_save_keeps_note', …)            // initialNote 'Hàng NCC A', initialDescription 'mô tả' → updateProfile(note: 'Hàng NCC A', description: 'mô tả')
test('profile_sends_expected_version', …)     // expectedVersion 7 → updateProfile(expectedVersion: 7)
test('stale version message', …)              // ném staleProductVersion → errorMessage 'Sản phẩm đã được cập nhật ở nơi khác. Vui lòng tải lại.'
// sửa: ca 1 → skuError 'SKU "PATE85" đã được sử dụng' (sku nhập 'pate85 ' → in hoa, trim); ca 2 → 'Barcode "893…" đã được sử dụng'; t93_sp05_empty_name_sets_name_error → 'Tên nội bộ không được bỏ trống'
// product_note_edit_cubit_test.dart
test('note_save_keeps_profile_from_pcc', …)   // product (name 'A', sku 'AMX500', barcode 'b', tradeName 't', description 'd', version 3) → updateProfile đúng các giá trị đó + note mới + expectedVersion 3
test('blank note sends null', …)              // '   ' → note null
test('hasChanges trims', …)                   // initial 'x', gõ ' x ' → false
test('error message', …)                      // ném Exception → errorMessage 'Không lưu được ghi chú'
// product_images_maintenance_cubit_test.dart (thêm)
test('add_files_filters_extension', …)        // [a.jpg, b.pdf, c.heic] → requestMaintenanceImageUpload 1 lần; failure 'Chỉ nhận ảnh JPG, PNG hoặc WebP.'
test('add_files_caps_at_8', …)                // có 3, thả 7 ảnh → 5 lần tải; errorMessage 'Chỉ được tải lên tối đa 8 ảnh.'
test('add_files_blob_path_uses_mime_type', …) // XFile.fromData(bytes, mimeType: 'image/png', path: 'blob:http://x/1') (không đuôi) → được nhận; requestMaintenanceImageUpload(contentType 'image/png')
test('add_files_png_by_name', …)              // XFile.fromData(bytes, path: '/tmp/a.png') (không mimeType) → contentType 'image/png' (trước đây đúng; giữ)
// Lưu ý: test chạy trên VM, `XFile.name` của cross_file io lấy từ `path` (bỏ qua tham số `name`) ⇒ ca web "blob + chỉ có name" kiểm tay (Kiểm tay: chọn PNG trên web).
test('cannot save while uploading', …)        // trong lúc upload (completer chưa xong) canSave == false
test('images_send_expected_version', …)       // expectedVersion 5 → updateImages(expectedVersion: 5)
// product_custom_field_group_edit_cubit_test.dart (sửa ca `loadGroup failure…`)
test('load failure emits Error and retry reloads', …) // getProductValues ném → Error('Lỗi tải dữ liệu' hoặc câu lỗi); retry() → gọi lại cùng productId, groupId
test('missing group emits Error', …)          // nhóm không có → Error('Nhóm thông tin không tồn tại')
// mapper
test('snapshot_from_control_center', …)       // listItemFromControlCenter(cc version 9, note 'n', description 'd', trackingMode lot) → version 9, notes 'n', description 'd', trackingMode lot
```

- [ ] **Step 2: Chạy, đỏ** — `cd apps/erp && flutter test test/features/catalog/logic/ test/features/catalog/presentation/mappers/`
- [ ] **Step 3: Cài đặt** Q8–Q10, Q13–Q18. `pickImages(file)`: `FilePicker.pickFiles(type: custom, allowedExtensions: ['jpg', 'jpeg', 'png', 'webp'], allowMultiple: true, withData: kIsWeb)` → `addFiles(result.xFiles)`; `gallery` → `addFiles(picked)`, `camera` → `addFiles([picked])` — truyền `XFile` nguyên, không dựng lại từ `path` (Q8). Màn tạo (`product_guided_create_cubit.dart:230-236`) đổi cùng cách; `allowedExtensions` cả hai bỏ `heic` (Q9). Fake backend đã kiểm `expectedVersion` + tăng `version` (`_ensureMaintenanceAllowed`, `_markUpdated` trong `fake_catalog_backend.dart`) — không cần sửa.
- [ ] **Step 4: Chạy, xanh** — lệnh Step 2 + `flutter test test/features/catalog/presentation/pages/product_profile_maintenance_e2e_test.dart test/features/catalog/product_tracking_fields_test.dart`

### Task 2: Route hộp thoại + khung biểu mẫu

**Files:**
- Create: `apps/erp/lib/features/catalog/presentation/routing/product_pcc_base.dart`, `presentation/widgets/pcc/product_form_dialog.dart` (`ProductFormDialog`, `ProductFormDialogFooter`)
- Modify: `apps/erp/lib/features/catalog/presentation/widgets/pcc/product_route_dialog.dart` (F2: thêm `footer`; × → `Navigator.maybePop`, Q3), `presentation/routing/product_subroute_page.dart` (F2: nền mờ → `Navigator.maybePop`, Q3), `apps/erp/lib/core/router/app_router.dart` (Q1: xoá 4 route top-level; thêm 4 route con dưới `':productId'` và dưới `/products/items/:productId/view`), `ProductPccActions` (F2, `widgets/pcc/product_pcc_parts.dart`: Q2, Q16 — gồm `openChecklist`), `presentation/pages/product_readiness_checklist_page.dart` (2 CTA: Q2)
- Modify (harness): `apps/erp/test/features/catalog/catalog_e2e_harness.dart` (route `profile-maintenance` 250-261 / 360-371, `custom-fields/edit` 166 / 264 / 385: giữ đường dẫn top-level trong harness riêng — chỉ đổi kiểu `extra` nếu Task 1 đổi), `test/features/catalog/presentation/pages/product_readiness_checklist_page_test.dart` (route giả 67, 79 đổi thành con của `/products/items/:productId`)
- Test: Create `apps/erp/test/features/catalog/presentation/routing/product_form_subroute_test.dart`, `routing/product_pcc_base_test.dart`

**Interfaces:**
- Consumes: F2 `rootNavigatorKey`, `ProductSubroutePage`, `ProductSubrouteScope`, `ProductRouteDialog`, `ProductPccLocation`, `ProductPccActions`.
- Produces: `String productPccBase(String location)`; `ProductRouteDialog({…, Widget? footer})`; `ProductFormDialog({required String title, String? subtitle, required List<Widget> groups, Widget? footer})`; `ProductFormDialogFooter({required VoidCallback? onCancel, required VoidCallback? onSave, required bool saveEnabled, bool isLoading = false, String saveLabel = 'Lưu thay đổi', Key? saveKey})`.

- [ ] **Step 1: Viết test (đỏ)**

```dart
// product_pcc_base_test.dart
test('base', …)   // '/products/items/p1/checklist' → '/products/items/p1'; '/products/items/p1/view/checklist' → '/products/items/p1/view'; '/products/items/p1?x=1' → '/products/items/p1'
// product_form_subroute_test.dart (router thật, fake backend)
for (final x in ['profile-maintenance', 'images-maintenance', 'note', 'custom-fields/edit']) {
  testWidgets('${x}_dialog_over_area_at_1280', …)  // go PCC p1, chạm dòng tương ứng (UI thật) → ProductRouteDialog; bảng + ngăn PCC vẫn trong cây (skipOffstage: false); không thanh dưới mới
  testWidgets('${x}_full_page_at_390', …)          // không ProductRouteDialog; trang có ←/‹
}
testWidgets('form_dialog_footer_layout', …)        // 1280 hồ sơ: 'Huỷ' và 'Lưu thay đổi' cùng hàng, 'Huỷ' bên trái, cạnh phải nút lưu cách mép hộp 24, cao 40
testWidgets('back_closes_dialog_reloads_pcc_once', …) // 1280 hồ sơ, router.go('/products/items/p1') → hộp đóng, getControlCenter +1 đúng 1 lần (F2 Q5)
testWidgets('view_pushes_view_paths', …)           // push '/products/items/p1/view' → 'Ghi chú' → URL '/products/items/p1/view/note'
testWidgets('checklist_from_view_pushes_view_images', …) // '/products/items/p3/view' → banner → 'Quản lý ảnh' → URL '/products/items/p3/view/images-maintenance'
testWidgets('no_extra_redirects', …)               // go('/products/items/p1/note') không extra → '/products/items/p1'
testWidgets('profile_then_note_no_stale', …)       // fake kiểm version: lưu hồ sơ → về PCC (tải lại) → 'Ghi chú' → lưu → toast 'Đã lưu ghi chú sản phẩm', không 'Sản phẩm đã được cập nhật ở nơi khác…'
testWidgets('checklist_images_sends_version', …)   // p3 (thiếu ảnh): banner → checklist → 'Quản lý ảnh' → thêm 1 ảnh qua fake (gọi cubit.addFiles / fake picker) → lưu → recording updateImages(expectedVersion: <version PCC vừa tải lại>) khác null; toast 'Đã cập nhật ảnh sản phẩm'
testWidgets('close_and_scrim_use_maybe_pop', …)    // 1280 hồ sơ: bọc thân bằng PopScope(canPop: false) giả → × và chạm nền mờ không đóng hộp (chứng minh đi qua maybePop); checklist (không PopScope) × vẫn đóng
```

- [ ] **Step 2: Chạy, đỏ** — `cd apps/erp && flutter test test/features/catalog/presentation/routing/`
- [ ] **Step 3: Cài đặt** Q1–Q3, Q16 (phần đẩy). Bốn trang tạm thời: `isDialog` → `ProductFormDialog(title, subtitle: tên, groups: [<thân hiện có>], footer: ProductFormDialogFooter(…))`, không → khuôn hiện có (thân web viết ở Task 3, 4).
- [ ] **Step 4: Chạy, xanh** — lệnh Step 2 + `flutter test test/features/catalog/presentation/catalog_5w_behavior_preservation_test.dart test/features/catalog/presentation/catalog_t2f1_area_test.dart test/features/catalog/presentation/pages/product_readiness_checklist_page_test.dart test/features/catalog/presentation/t2f3_behavior_preservation_test.dart` (ca `subscreen_full_page_and_back` của F1 đổi: 1280 → hộp thoại, 390 → toàn màn).

### Task 3: Hồ sơ, Ghi chú, Nhóm bổ sung (web + iPhone)

**Files:**
- Modify: `apps/erp/lib/features/catalog/presentation/pages/product_profile_maintenance_page.dart` (Q4, Q5; truyền `initialNote` / `initialDescription` / `expectedVersion` từ `product`), `pages/product_note_edit_page.dart` (Q11, Q15: `BlocProvider(ProductNoteEditCubit)`), `pages/product_custom_field_group_edit_page.dart` (Q12, Q13), `widgets/custom_fields/product_custom_field_input_widget.dart` (`bottomGap`)
- Test: Create `apps/erp/test/features/catalog/presentation/pages/product_profile_maintenance_page_test.dart`, `pages/product_custom_field_group_edit_page_test.dart`; Modify `pages/product_note_edit_page_test.dart` (H8: repository giả qua cubit, giữ kỳ vọng)

**Interfaces:**
- Consumes: Task 1 (cubit), Task 2 (`ProductFormDialog`, `ProductFormDialogFooter`).
- Produces: `ProductCustomFieldInputWidget({…, double bottomGap = 24})`.

- [ ] **Step 1: Viết test (đỏ)** — dựng trang trong `ProductSubrouteScope(isDialog: true|false)`:

```dart
// hồ sơ
testWidgets('dialog: title subtitle groups footer', …)  // 'Hồ sơ sản phẩm', 'Amoxicillin 500mg', 'Tên nội bộ','Tên thương mại','SKU','Barcode', Divider giữa nhóm, 'Quản lý theo lô','Bắt buộc hạn dùng', 'Huỷ','Lưu thay đổi'
testWidgets('locked shows warning and disables switches', …) // hasInventoryMovements → 'Đã có biến động kho, không đổi được.'; 2 VSwitch enabled false
testWidgets('page keeps current layout', …)             // isDialog false: VPageScaffold 'Hồ sơ sản phẩm', không subtitle, ProductFormBottomBar
testWidgets('sku duplicate under field no toast', …)    // 'SKU "PATE85" đã được sử dụng' dưới ô, không VToast
testWidgets('profile_resize_keeps_input', …)            // router thật 1280 → gõ 'Amoxi mới' → tester.view 700 → ô còn 'Amoxi mới', btn_profile_maintenance_save bật; về 1280 vẫn còn
// ghi chú
testWidgets('note dialog', …)                           // 'Ghi chú', phụ tên, 'Ghi chú riêng cho chính bạn. Không hiển thị cho khách hàng.', input_product_note, btn_note_save tắt tới khi gõ
// nhóm bổ sung
testWidgets('cf dialog fields gap 16', …)               // 'Thông tin dược', phụ tên; khoảng cách đáy ô cuối tới chân = 16 + 8
testWidgets('cf loading', …)                            // 'Trường thông tin' + CircularProgressIndicator, không 'Lưu thay đổi'
testWidgets('cf all inactive no footer', …)
testWidgets('cf empty group text', …)                   // 'Không có trường thông tin nào được cấu hình.'
testWidgets('cf error retry', …)                        // Error('Lỗi tải dữ liệu') → câu + 'Thử lại' → cubit.retry() (getProductValues gọi lại cùng productId); cả 2 khuôn
testWidgets('text scale 2 at 320 no overflow', …)       // 3 trang, khuôn trang
```

- [ ] **Step 2: Chạy, đỏ** — `cd apps/erp && flutter test test/features/catalog/presentation/pages/product_profile_maintenance_page_test.dart test/features/catalog/presentation/pages/product_note_edit_page_test.dart test/features/catalog/presentation/pages/product_custom_field_group_edit_page_test.dart`
- [ ] **Step 3: Cài đặt** theo "Code prototype", bảng ánh xạ, Q4, Q5, Q11–Q13. Khuôn trang giữ widget hiện tại (chỉ dời controller / listener lên State chung).
- [ ] **Step 4: Chạy, xanh** — lệnh Step 2 + `flutter test test/features/catalog/presentation/pages/product_profile_maintenance_e2e_test.dart test/features/catalog/presentation/t2f3_behavior_preservation_test.dart`

### Task 4: Ảnh (web: vùng thả + lưới 4 cột)

**Files:**
- Create: `apps/erp/lib/features/catalog/presentation/widgets/pcc/product_images_web_body.dart` (`ProductImagesWebBody`, `_ImageDropZone`, `_WebImageTile`, `_WebUploadingTile`)
- Modify: `apps/erp/lib/features/catalog/presentation/pages/product_images_maintenance_page.dart` (Q4, Q6, Q10: `saveEnabled: cubit.canSave` cả 2 khuôn; truyền `expectedVersion: product.version`)
- Test: Create `apps/erp/test/features/catalog/presentation/widgets/pcc/product_images_web_body_test.dart`; Modify `pages/product_images_maintenance_page_test.dart` (2 ca `t93_sp06_*` giữ, chạy cả 2 khuôn)

**Interfaces:**
- Consumes: Task 1 (`addFiles`, `canSave`), Task 2 (khung).
- Produces: `ProductImagesWebBody({required ProductImagesMaintenanceState state, bool acceptsDrop = kIsWeb, required VoidCallback onPick, required ValueChanged<List<XFile>> onDrop, required ValueChanged<int> onSetPrimary, required ValueChanged<int> onRemove, required VoidCallback onPreview})`.

- [ ] **Step 1: Viết test (đỏ)** — hộp 560:

```dart
testWidgets('drop zone and grid of 4', …)          // acceptsDrop true (DropTarget initState chỉ setMethodCallHandler, chạy được trong test): 'Kéo thả ảnh vào đây', 'Tối đa 8 ảnh cho mỗi sản phẩm.', 'Chọn ảnh từ máy'; 3 ảnh → 3 ô cùng hàng, rộng ô = (512 - 36) / 4
testWidgets('cover tag', …)                         // ô đầu 'Mặc định'
testWidgets('full disables drop', …)                // 8 ảnh: 'Đã đạt tối đa 8 ảnh. ' + 'Xóa bớt ảnh nếu muốn thêm ảnh mới.'; nút 'Chọn ảnh từ máy' tắt; Opacity VOpacity.disabled
testWidgets('uploading tile and save disabled', …)  // status uploading → ô cuối có CircularProgressIndicator; btn_images_maintenance_save tắt; nút chọn tắt
testWidgets('no drop target without acceptsDrop', …) // acceptsDrop false: không DropTarget; 'Thêm ảnh từ máy'; nút → ProductImageAddSheet
testWidgets('x on hover', …)                        // tester.createGesture(kind: PointerDeviceKind.mouse) + addPointer ngoài ô: ✕ ẩn (opacity 0) tới khi hover ô; hover → chạm ✕ → 'Xóa ảnh sản phẩm?'
testWidgets('x_visible_without_mouse', …)           // không thêm chuột (mouseIsConnected false) → ✕ hiện ở mọi ô
testWidgets('tap tile sets primary', …)             // chạm ô 2 → onSetPrimary(1)
testWidgets('pick uses gallery', …)                 // 'Chọn ảnh từ máy' → onPick; trang gọi pickImages(ProductImageSource.gallery)
testWidgets('preview link', …)                      // 'Xem trước ảnh' chỉ khi có ảnh → onPreview
testWidgets('empty', …)                             // 0 ảnh: vùng thả + câu gợi ý, không lưới, không 'Xem trước ảnh'
```

Thả tệp: gọi thẳng `onDrop` (desktop_drop không giả lập được trong widget test); ghi ở Kết quả là kiểm tay.

- [ ] **Step 2: Chạy, đỏ** — `cd apps/erp && flutter test test/features/catalog/presentation/widgets/pcc/product_images_web_body_test.dart test/features/catalog/presentation/pages/product_images_maintenance_page_test.dart`
- [ ] **Step 3: Cài đặt** Q6, Q7, Q10, Q24 theo `imagesBody` + CSS `.t2im-*`.
- [ ] **Step 4: Chạy, xanh** — lệnh Step 2 + `flutter test test/features/catalog/logic/product_images_maintenance_cubit_test.dart test/features/catalog/presentation/t2f3_behavior_preservation_test.dart`

### Task 5: SP-08 hỏi khi rời

**Files:**
- Create: `apps/erp/lib/features/catalog/presentation/routing/product_leave_guard.dart`
- Modify: `apps/erp/lib/features/catalog/presentation/pages/product_custom_field_group_edit_page.dart` (Q20: `PopScope`, `register`, nút gọi `maybePop`), `apps/erp/lib/core/router/app_router.dart` (2 route `custom-fields/edit`: `onExit: ProductLeaveGuard.onExit`), `presentation/widgets/unsaved_changes_confirm_sheet.dart` (Q21)
- Test: Create `apps/erp/test/features/catalog/presentation/pages/product_custom_field_leave_test.dart`, `routing/product_leave_guard_test.dart`

**Interfaces:**
- Produces: `abstract final class ProductLeaveGuard { static void register(Future<bool> Function() confirm); static void unregister(Future<bool> Function() confirm); static FutureOr<bool> onExit(BuildContext context, GoRouterState state); }`.

- [ ] **Step 1: Viết test (đỏ)** — router thật, nhóm "Thông tin dược":

```dart
for (final w in [390.0, 1280.0]) {
  for (final how in ['close', 'cancel', 'back', 'scrim', 'esc', 'browser_back']) {
    testWidgets('leave_${how}_asks_when_dirty_$w', …)  // đổi 'Hàm lượng (mg)' → thoát kiểu `how` ('close'/'scrim' chỉ 1280; 'back' chỉ 390; browser_back = router.go('/products/items/p1')) → 'Thoát mà không lưu?', 'Thay đổi chưa lưu sẽ bị mất.'
  }
  testWidgets('stay_keeps_values_and_url_$w', …)       // 'Ở lại' → URL còn '/products/items/p1/custom-fields/edit', ô còn '250'; getControlCenter không gọi thêm (listener F2 không tải lại vì URL chớp)
  testWidgets('leave_closes_once_$w', …)               // 'Thoát' → URL '/products/items/p1', không hỏi lần hai
  testWidgets('not_dirty_no_ask_$w', …)                // chưa sửa → × / ← đóng ngay
  testWidgets('save_success_no_ask_$w', …)             // sửa → lưu → toast, đóng, không hỏi
}
testWidgets('browser_back_while_asking_single_sheet', …) // 1280: sửa → × → hộp hỏi mở → router.go('/products/items/p1') → find.text('Thoát mà không lưu?') findsOneWidget; 'Ở lại' → URL router còn '/custom-fields/edit'
testWidgets('unsaved_confirm_dialog_at_900', …)       // 900: VSheetDialog (không BottomSheet)
testWidgets('profile_and_note_do_not_ask', …)         // hồ sơ / ghi chú đã sửa → ← đóng ngay (KI-23)
// product_leave_guard_test.dart
test('onExit without registration is true', …); test('unregister other fn keeps current', …)
```

- [ ] **Step 2: Chạy, đỏ** — `cd apps/erp && flutter test test/features/catalog/presentation/pages/product_custom_field_leave_test.dart test/features/catalog/presentation/routing/product_leave_guard_test.dart`
- [ ] **Step 3: Cài đặt** Q20–Q22 (× và nền mờ đã đổi sang `maybePop` ở Task 2, Q3; `_asking` chống hỏi chồng). Còn đường thoát nào gọi `pop` thẳng (← của `VPageScaffold`, "Huỷ") → đổi `maybePop`, ghi ở Kết quả.
- [ ] **Step 4: Chạy, xanh** — lệnh Step 2 + test có sẵn của `upsert_custom_field_group_page` / `upsert_custom_field_page` (`grep -rln "btn_unsaved_" apps/erp/test`) + `flutter test test/features/catalog/presentation/t2f3_behavior_preservation_test.dart`

### Task 6: Golden + đối chiếu ảnh + tài liệu

**Files:**
- Create: `apps/erp/test/features/catalog/presentation/t2f3_subscreens_golden_test.dart`
- Modify: `docs/refactor/PLAN.md` (dòng Theme 2: T2-F3 trạng thái), `docs/refactor/CHECKLIST.md` (SP-05…08), `docs/requirements/TH-02-san-pham-va-gia-ban.md` (US-03.5 thêm "FR-05: Rời màn khi đã sửa → 'Thoát mà không lưu? — Thay đổi chưa lưu sẽ bị mất.' ('Ở lại' / 'Thoát')"; US-03.2 FR-03 / US-03.4 ghi "gửi đủ trường hồ sơ + ghi chú hiện có"), `specs/themes/theme-02/03.design/prototype/html/README.md` (đợt 3 điểm 65–75: ghi "web: hộp thoại T2-F3" ở 65, 73; "đã sửa T2-F3" ở 74, 75 (tải lỗi); điểm 68 ghi Q19)

**Interfaces:**
- Consumes: dữ liệu `app/sub.js` (`profileState`, `imagesState`, `noteState`, `customFieldsState`) chép thành DTO trong test; ảnh minh hoạ → ảnh mẫu `test/fixtures` hoặc ô màu như F2.

- [ ] **Step 1: Golden** theo khuôn F2 Task 6 (`loadInterFont`, `repoRoot()`; ghi `docs/refactor/plans/T2/img/T2-F3/flutter-<ca>-<rộng>.png`): mọi ca ở bảng Ảnh × 390 / 1280 (web dựng cả khu: `StoreShell` + `ProductAreaWide` + ngăn PCC + hộp thoại), cộng 3 ca 900. Ca ảnh web: `acceptsDrop: true` và thêm con trỏ chuột ngoài lưới (✕ ẩn như prototype).
- [ ] **Step 2: Chạy** — `cd apps/erp && flutter test test/features/catalog/presentation/t2f3_subscreens_golden_test.dart --update-goldens`
- [ ] **Step 3: So từng cặp ảnh**; sửa lệch > 2 px; lệch chấp nhận ghi ở Kết quả.
- [ ] **Step 4: Kiểm toàn phạm vi** — `cd apps/erp && flutter test test/features/catalog && dart analyze lib test && dart run tool/check_feature_imports.dart`. Kỳ vọng: PASS; không info / warning mới; không vi phạm import mới.
- [ ] **Step 5: Tài liệu** (Files ở trên); liệt kê toàn bộ file đã sửa ở Kết quả.

## Kiểm tay (người dùng)

- [ ] Web 1280: Hồ sơ / Ảnh / Ghi chú / nhóm bổ sung mở thành hộp thoại trên khu; lưu → toast, PCC cập nhật; Back trình duyệt đóng hộp.
- [ ] Sản phẩm có ghi chú: sửa hồ sơ, lưu → ghi chú còn; sửa ghi chú → hồ sơ không đổi.
- [ ] Ảnh web: kéo thả 1 ảnh từ máy vào vùng thả (Chrome); thả tệp PDF → báo; "Chọn ảnh từ máy"; rê chuột hiện ✕; đủ 8 ảnh → vùng mờ.
- [ ] Nhóm bổ sung: sửa rồi ×, nền mờ, Esc, Back trình duyệt → hỏi; "Ở lại" giữ dữ liệu.
- [ ] Back trình duyệt thật (Chrome) → "Ở lại": xem thanh địa chỉ (còn `/custom-fields/edit` hay đã lùi về PCC) và bấm Back lần nữa; lệch → ghi giới hạn ở Kết quả hoặc `restore` (Q20). Khi hộp hỏi đang mở, bấm Back trình duyệt → chỉ một hộp.
- [ ] Ảnh web: chọn 1 PNG và 1 WebP (từ "Chọn ảnh từ máy" và kéo thả) → tải được, ảnh hiện đúng (Q8, content-type theo `name` / `mimeType`).
- [ ] Web: màn tạo sản phẩm bước Ảnh → "Chọn tệp" chọn được ảnh (Q9, không còn "Không mở được trình chọn ảnh.").
- [ ] iPad ngang (nếu có): hộp Ảnh không lỗi plugin, ✕ luôn hiện, nút mở sheet 3 nguồn.
- [ ] Web 900: hộp thoại trên ngăn đè; "Thoát mà không lưu?" là hộp thoại.
- [ ] iPhone: 4 màn như cũ; nhóm bổ sung ← khi đã sửa → sheet hỏi; vuốt quay lại bị chặn khi đã sửa.
- [ ] CHECKLIST SP-05…08 cột "Mới".

## Kết quả

Làm 2026-12-09 (không commit; để ở working tree).

**Task 0** (`test/features/catalog/presentation/t2f3_behavior_preservation_test.dart`, 7 ca xanh trước và sau). Ca `t0_checklist_cta_opens_images` yếu (thoát sớm khi không có banner) nên bỏ; thay bằng `checklist_from_view_pushes_view_images` và `checklist_images_sends_version` ở `routing/product_form_subroute_test.dart`.

**File tạo** (`apps/erp/lib/features/catalog/`): `logic/product_note_edit_cubit.dart`; `presentation/routing/product_pcc_base.dart`, `product_leave_guard.dart`; `presentation/widgets/pcc/product_form_dialog.dart`, `product_images_web_body.dart`; `presentation/utils/product_subroute_toast.dart`.

**File sửa chính:** `core/router/app_router.dart` (4 route con SP-05…08 dưới `/products/items/:id` và `/view`, bỏ 4 route cấp cao; `custom-fields/edit` có `onExit`), 4 trang hồ sơ / ảnh / ghi chú / nhóm bổ sung, `product_readiness_checklist_page.dart`, `product_pcc_parts.dart`, `product_route_dialog.dart`, `unsaved_changes_confirm_sheet.dart`, cubit hồ sơ / ảnh / guided create / nhóm bổ sung, `ProductListItemModel` (+`description`, `version`) và mapper.

**Sửa lỗi Q14–Q22:** lưu hồ sơ không còn xoá ghi chú / mô tả; lưu ghi chú gửi đủ hồ sơ; hồ sơ / ảnh / ghi chú gửi `version`; câu lỗi theo TH-02 (tên trống, SKU / barcode trùng); lỗi tải nhóm bổ sung có "Thử lại"; chọn tệp ảnh chạy trên web (`withData`, XFile, JPG/PNG/WebP, tối đa 8, thả tệp); SP-08 hỏi "Thoát mà không lưu?" cả nút ×, Huỷ, Esc, Back trình duyệt.

**Lệch ảnh chấp nhận** (`t2f3_subscreens_golden_test.dart`, 45 ảnh `flutter-*` ở `img/T2-F3/`): golden chỉ vẽ hộp thoại trên nền mờ, không vẽ khu Sản phẩm phía sau như prototype; ảnh mẫu là ô màu đặc, không phải hình minh hoạ; nút "Lưu thay đổi" ở ca `default` mờ như prototype.

**Quyết định tôi tự chốt:** (1) thêm tham số `acceptsDrop` (mặc định `kIsWeb`) cho trang ảnh để golden dựng được nhánh web; (2) chân hộp thoại cao 40 (VButton mặc định 48); (3) nhãn trong hồ sơ dùng `Expanded` để không tràn ở cỡ chữ ×2; (4) checklist rơi về `/products/items/<id>` khi không suy ra được gốc PCC từ URL; (5) `productPccBase` suy gốc `/view` hay không từ URL hiện tại.

**Lệnh kiểm:** `flutter test test/features/catalog` → 836 xanh, 23 lỗi, toàn bộ nằm ở e2e custom_field_config, guided_create, measurement_units, store_price_rule, readiness, change_history, profile_maintenance (ảnh fr02_02/03, fr04_01); `e2e_e02_u03_fr02_04` còn tìm câu cũ "Vui lòng nhập tên nội bộ sản phẩm." — thuộc F4–F6 / baseline, cần soát lại khi làm các plan đó. `dart analyze lib test` sạch. `dart run tool/check_feature_imports.dart` còn báo R1 ở partner / inventory / pricing (không thuộc catalog). Không chạy `flutter test` toàn app.

**Còn kiểm tay:** Back trình duyệt + "Ở lại" giữ URL; thả tệp và chọn PNG / WebP trên web thật; iPad ngang; nền khu Sản phẩm phía sau hộp thoại ở 900.

## Review

Rà 2026-12-09 trên working tree (chưa commit). Đã chạy: 13 file test phạm vi F3 → 119 xanh; `flutter test test/features/catalog` → 23 lỗi, **cả 23 đều có tên trong `TEST-BASELINE.md`** (đối chiếu từng ca, không có hồi quy mới); `dart analyze` catalog + router sạch; `check_feature_imports` xem R2.

### R1 — ✅ Đã sửa 2026-12-09: snapshot từ PCC làm sống lại trường đã xoá (hỏng Review Focus 1, Q14, Q15)

- **Nguyên nhân:** `CatalogUiMapper.listItemFromControlCenter` (`presentation/mappers/catalog_ui_mapper.dart:138-166`) gọi `seed.copyWith(...)`, mà `ProductListItemModel.copyWith` dùng `x ?? this.x` (`product_list_item_model.dart:110-126`) ⇒ PCC trả `null` thì giữ giá trị cũ của `base`. `ProductControlCenterPage` còn gán `_product = listItemFromControlCenter(cc, base: _product)` mỗi lần tải (`product_control_center_page.dart:185-188`) ⇒ trường nào đã có giá trị thì không bao giờ về `null`. `base` ban đầu là dòng danh sách (có `tradeName`, `sku`, `barcode`).
- **Ca hỏng:**
  1. Sản phẩm có ghi chú "X" → Ghi chú, xoá trắng, lưu (note = null) → mở Hồ sơ → `initialNote` = "X" (từ `_product`) → sửa tên, lưu → **ghi chú "X" quay lại**.
  2. Hồ sơ: xoá "Tên thương mại" "T", lưu → Ghi chú, lưu → `ProductNoteEditCubit` gửi `commercialName: 'T'` → **tên thương mại quay lại**. Mở lại Hồ sơ cũng thấy "T".
  3. Tương tự với `sku`, `barcode`, `description`; `imageUrl` (xoá hết ảnh → ảnh đại diện cũ còn trên PCC). `images` không bị (DTO không null, mặc định `[]`).
- **Sửa:** trong `listItemFromControlCenter`, các trường do PCC sở hữu (`name`, `tradeName`, `sku`, `barcode`, `imageUrl`, `notes`, `description`, `version`, `images`, `trackingMode`, `expiryRequired`, `hasInventoryMovements`, `businessStatus`, `baseUnit`, `stockQty`) gán thẳng từ `cc` (dựng `ProductListItemModel(...)` mới), chỉ lấy từ `base` các trường riêng của danh sách (giá, `readinessStatus`, `stockLabel`, …). Không đổi ngữ nghĩa `copyWith` (nơi khác đang dựa vào).
- **Test thêm:** mapper `snapshot_clears_nulls` — `base` có `tradeName 'old'`, `notes 'n'`, `sku`, `barcode`, `description`, `imageUrl`; `cc` trả null → kết quả null hết. Router thật `note_cleared_then_profile_save_keeps_empty` — ca 1 ở trên, kiểm `updateProfile(note: null)`; `trade_name_cleared_then_note_save` — ca 2, kiểm `updateProfile(commercialName: null)`.

### R2 — ✅ Đã sửa 2026-12-09: thêm vi phạm import mới (Global Constraints "không thêm vi phạm")

- `logic/product_note_edit_cubit.dart:5` import `../presentation/models/product_list_item_model.dart` → `check_feature_imports` báo **R2** (logic → presentation). File mới nên là vi phạm mới; Kết quả ghi "chỉ còn R1 ở partner / inventory / pricing" là chưa đúng. (R2 của `product_images_maintenance_cubit.dart:9-10` có từ trước.)
- Lỗi gốc ở plan: Task 1 Interfaces đặt chữ ký `ProductNoteEditCubit({…, required ProductListItemModel product})`.
- **Sửa:** cubit nhận giá trị thuần như cubit hồ sơ: `productId`, `name`, `tradeName`, `sku`, `barcode`, `description`, `expectedVersion`, `initialNote`; trang ghi chú tách từ `args.product`. Sửa `product_note_edit_cubit_test.dart` theo.

### R3 — Nên bổ sung: ca test plan có mà chưa viết (Kết quả không ghi)

| Task | Ca thiếu | Ghi chú |
|---|---|---|
| 0 | `t0_images_set_primary_and_save`, `t0_images_delete_asks`, `t0_custom_fields_validation_under_field` | Kết quả ghi "7 ca", file có 6 (thêm `t0_images_save_disabled_until_change`, `t0_direct_url_without_extra_goes_back_to_pcc` không có trong plan) |
| 3 | `sku duplicate under field no toast` | Q19 chưa có test widget |
| 3 | `cf dialog fields gap 16` | có `cf dialog title subtitle footer`, không đo khoảng cách |
| 4 | `pick uses gallery`; phần "save disabled" của `uploading tile and save disabled` | `canSave` chỉ kiểm ở cubit; Review Focus 4 ghi Task 4 `save_disabled_while_uploading` |
| 2 | `close_and_scrim_use_maybe_pop` → `close_button_closes_dialog` | **chấp nhận**: Task 5 `leave_close/scrim_asks_when_dirty_1280` đã chứng minh × và nền mờ đi qua `maybePop` |

### R4 — Người dùng quyết: golden không vẽ khu Sản phẩm phía sau

Task 6 Step 1 yêu cầu "web dựng cả khu: `StoreShell` + `ProductAreaWide` + ngăn PCC + hộp thoại"; golden hiện chỉ có hộp thoại trên nền mờ xám. Ca 900 (hộp thoại trên ngăn đè) vì vậy không đối chiếu được. Kết quả đã ghi là lệch chấp nhận — cần người dùng đồng ý hoặc làm lại theo khuôn golden của F2.

### R5 — Nhỏ (không chặn)

- `_WebImageTile` (`product_images_web_body.dart`): `Focus(onFocusChange:)` bọc ngoài `InkWell` tự nó cũng nhận focus ⇒ Tab dừng 2 lần ở mỗi ô (lần đầu không làm gì). Đổi sang `InkWell(onFocusChange: …)` hoặc `Focus(canRequestFocus: false, skipTraversal: true)`.
- `addFiles` không tự chặn khi `status == uploading` (UI đã tắt vùng thả / nút nên chưa lộ); thêm `if (state.status == uploading) return;` cho chắc.
- Nằm ngoài plan nhưng hợp lý: `presentation/utils/product_subroute_toast.dart` (`popWithSuccessToast`, toast thành công trên messenger của app vì `ProductSubroutePage` có `ScaffoldMessenger` riêng) — nên ghi vào Quyết định (Q23).
- So ảnh `images__default-1280`: đầu hộp thoại Flutter thấp hơn prototype ~6 px, viền đứt vùng thả nhạt hơn — trong ngưỡng, ghi ở Kết quả nếu giữ.

### Đạt

Q1 route con (cả `/view`, `name` hậu tố `.view`, `onExit` 2 route SP-08); Q2 `productPccBase` + checklist; Q3 `maybePop` ở ×, nền mờ, Esc; Q4 controller / cubit trên chỗ rẽ khuôn (route giữ `GlobalKey` thân); Q8–Q10 (`XFile` nguyên, mime → tên → path, lọc + cắt 8, một toast, `withData: kIsWeb`, bỏ `heic` cả màn tạo, `canSave`); Q13 `Error` + "Thử lại"; Q14 gửi `note` / `description` cũ (đúng khi snapshot đúng — xem R1); Q17 `expectedVersion` 3 màn; Q18 câu lỗi; Q20–Q22 `PopScope` + `ProductLeaveGuard` + `_asking` chống hỏi chồng, `_leaving` trước `pop` (go_router gọi `onExit` cả khi `pop`, đã tính); Q21 rẽ `isWideLayout`.

### Đã sửa R1, R2 (2026-12-09)

- **R1:** `catalog_ui_mapper.dart` `listItemFromControlCenter` dựng `ProductListItemModel(...)` mới: trường hồ sơ (`name`, `tradeName`, `sku`, `barcode`, `imageUrl`, `notes`, `description`, `images`, `version`, `businessStatus`, `tracking*`) lấy thẳng từ PCC kể cả null; `base` chỉ cấp giá, `readinessStatus`, `stockLabel`, `listPriceLabel`, `baseCost`, `industryInfo`; `stockQty`, `baseUnit` lấy PCC, null thì giữ `base` (không gửi lên RPC). `copyWith` giữ nguyên.
- **R2:** `ProductNoteEditCubit` nhận giá trị thuần (Task 1 Interfaces đã sửa theo); `product_note_edit_page.dart` tách từ `args.product`. `check_feature_imports` không còn dòng của file này.
- **Test thêm:** `catalog_ui_mapper_test.dart` `snapshot_clears_nulls`; `routing/product_form_subroute_test.dart` `note_cleared_then_profile_save_keeps_empty`, `trade_name_cleared_then_note_save` — đã kiểm ngược: đưa mapper về `??` thì 2 ca router đỏ (`Actual: 'Ghi chú A'`, `'TM cũ'`), sửa xong xanh. `product_note_edit_cubit_test.dart` đổi sang chữ ký mới.
- **Lệnh:** `flutter test` routing/, mappers/, logic/, `product_note_edit_page_test`, `product_profile_maintenance_page_test`, `product_custom_field_leave_test`, `t2f3_behavior_preservation_test`, `t2f2_behavior_preservation_test`, `t2f2_pcc_reload_test`, `product_control_center_page_test` → 318 xanh; `dart analyze` catalog sạch.
