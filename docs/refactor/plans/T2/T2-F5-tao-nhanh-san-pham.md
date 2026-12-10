# T2-F5 Tạo nhanh sản phẩm (SP-03) + Thêm ảnh sản phẩm — Implementation Plan

> Phase: 10-8 (Theme 2 về Flutter) · Trạng thái: Plan ✅ (người dùng duyệt 2026-12-08: 1A 2A 4A 6A 7A; web Q29 a–d OK; câu 3 → bỏ "Bỏ qua" + màn "Các mục", chân "Quay lại | Tiếp"; câu 5 → web mỗi lần một mục; review plan R1–R6 sửa xong, người dùng duyệt 2026-12-08) | Làm ✅ | Review ✅ (2026-12-10, sửa R1–R6)
> **Điều kiện bắt đầu: T2-F4 Làm ✅**. Dùng lại của plan trước: F1 `isWideLayout`, `_onCreateProduct` (F1 Q14: web `go` PCC mới, hẹp như cũ); F3 Q9 (chọn tệp trên web: `withData: kIsWeb` + `result.xFiles`, bỏ `heic` — **đã sửa ở `product_guided_create_cubit.dart` trong F3**, F5 không làm lại), F3 Q6 (`desktop_drop`, cờ `acceptsDrop` mặc định `kIsWeb`); F4 `ProductSegmentedChoice` + `ProductSegmentStyle.iphone`, F4 Q26 (sheet rẽ `isWideLayout`). Số dòng trong plan là code **trước F2** (lúc viết); chỗ F2…F4 dời thì gọi theo tên.
> Tài liệu: PLAN.md mục 10-8 dòng "Theme 2 (TH-02)"; TH-02 EP-02 (US-02.1…02.3, 02.5…02.8), mục 5.4; KI-14, KI-22; CHECKLIST SP-03. US-02.4 (tồn khởi tạo) **không** làm: đã chuyển sang TH-07 BJ-12 (`TH-07-kho.md:28`), code và prototype không có bước này (test `guided_create_no_stock_step`). Vì vậy "quay về bước 6" trong TH-02 US-02.6 FR-03 là chỉ số 4 (bước "Khung giá bán").

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking. **Không có bước commit** (AGENTS.md): xong mỗi task liệt kê file đã sửa ở mục Kết quả.

**Goal:** SP-03 có **hai bố cục mới** đúng prototype đã chốt. Web (≥ 840): đầu trang ← "Tạo nhanh sản phẩm", cột mục lục 264 bên trái (số / ✓ / !, tên mục, trạng thái), bên phải **chỉ thẻ của mục đang chọn** (ấn mục ở cột trái để đổi, mục đó tô đậm; không form dài, không Bỏ qua / Tiếp), chân dính "Huỷ | Lưu sản phẩm" canh phải. iPhone: mỗi bước một màn (thanh trên ← · tiêu đề · nút chữ "Lưu"; dải tiến độ "Bước i/N · Tiếp theo: …"; thân một bước; chân "‹ Quay lại | Tiếp", bước 1 không có "Quay lại", bước cuối "‹ Quay lại | Lưu sản phẩm"); không có màn "Các mục", không có "Bỏ qua" (người dùng chốt 2026-12-08). "Thêm ảnh sản phẩm": web là hộp thoại kéo thả, iPhone là action sheet iOS. Sửa kèm (Q19…Q27): tải cấu hình sai bước, ô nhận diện tạo controller mỗi lần vẽ, kiểm trùng mã chỉ khi bấm Enter, gửi lại tạo hai sản phẩm, đơn vị gõ dở chảy sang mục giá (web), nhãn % in sai số, "Tiếp" không khoá khi chưa có khung giá cửa hàng, mở thẳng link `/products/items/new` không thoát được, ảnh đang tải trên web hiện ô vỡ, câu 🔧 KI-14.

**Architecture:** Route `/products/items/new` giữ ở cấp trên, ngoài `StoreShell`, ở cả hai khổ (prototype vẽ không khung: `shell.js:59`). `ProductGuidedCreatePage` tạo cubit; `_ProductGuidedCreateView` (StatefulWidget) giữ **mọi** `TextEditingController` + `FocusNode` + `ScrollController` trong một State **trên** chỗ rẽ khuôn (một State cho 2 khuôn như F4 Q24). Rẽ `isWideLayout(context)` → `ProductCreateWebLayout` (← `createPageWeb`) / `ProductCreateStepperLayout` (← `createPage`). Thân 7+N mục là widget dùng chung trong `widgets/create/` (tham số `compact` = khuôn iPhone). Hàm thuần (tiêu đề bước, trạng thái từng mục, chữ tiến độ, % gọn, đơn vị đã chốt) vào `presentation/utils/product_create_view.dart` (không ở `logic/`: cần `formatCatalogCurrency` của `presentation/`, như F4 Q14); khoá "Tiếp" là getter của state (Q25). Cubit tải cấu hình ngay khi mở, có khoá idempotency; "Quay lại" dùng `prevStep`, lỗi kiểm đặt `activeStepIndex` về mục lỗi (cả 2 khuôn).

**Tech Stack:** Flutter 3.44.8, flutter_bloc, go_router 17.5.0, `c45_design_system` 1.10.0, `desktop_drop` 0.7.1, `image_picker`, `file_picker` 11, `flutter/cupertino.dart` (`CupertinoActionSheet`).

**Spec:** thiết kế "Theme 2 về Flutter" duyệt trong chat 2026-12-07 (chép ở T2-F1 mục "Thiết kế đã duyệt": F5 = SP-03; nguồn web = nhánh web của `create.js`, iPhone = nhánh "iPhone (chốt 2026-12-03)" của `create.js`). Nguồn hình: `app/create.js` (`createPage`, `createPageWeb`, `step*`, `priceBandsMobile`, `customFieldsMobile`, `sectionStatus`, `imageAddSheet`, `imageAddWeb`), ghép ở `app/main.js:291-297`; CSS `styles/t2.css` (thư mục `specs/themes/theme-02/03.design/prototype/html/`).

## Global Constraints

- Như T2-F1…F4. Giữ `Key`: `wgt_e02_u01_fr01_01` (trang, cả 2 khuôn), `input_guided_name`, `input_guided_sku`, `input_guided_barcode`, `input_guided_base_unit`, `input_guided_base_cost`, `input_guided_manual_list_price`, `input_guided_manual_floor_price`, `input_guided_note`, `switch_guided_tracking_mode`, `switch_guided_expiry_required`, `btn_open_duplicate_product`, `btn_guided_price_band_confirm` (nay ở chân iPhone, Q8), `dropdown_tenant_measurement_unit_matches`, **`btn_guided_save`** (iPhone: nút chữ "Lưu" trên thanh trên — luôn có; web: "Lưu sản phẩm" ở chân). Mới: `btn_guided_save_footer` (iPhone "Lưu sản phẩm" ở chân bước cuối), `btn_guided_cancel` (web), `btn_guided_step_prev` ("Quay lại"), `btn_guided_step_next` ("Tiếp"), `guided_section_<i>` (thẻ mục web), `guided_nav_<i>` (dòng mục lục web). Bỏ `btn_guided_price_band_skip` (không còn "Bỏ qua"). **Không** có trạng thái nào hai widget cùng `btn_guided_save`.
- Chữ (toast, câu kiểm tra) giữ nguyên trừ điều ghi ở Quyết định. Không đổi RPC, không migration (`create_guided_product` đã nhận `p_idempotency_key`; Q22 chỉ đổi chỗ sinh khoá ở app).
- Không sửa `c45_design_system`. Widget mới trong `features/catalog/presentation/`; không import `presentation/` của feature khác.
- Chỉ chạy test liệt kê ở từng task; **không** `flutter test` toàn app. `cd apps/erp && dart run tool/check_feature_imports.dart` không thêm vi phạm.

## Quyết định

| # | Quyết định | Lý do |
|---|---|---|
| Q1 | **Route giữ nguyên** `/products/items/new` (`app_router.dart:350-354`, khai báo trước `ShellRoute`, `name: 'products.items.new'`): cả hai khổ ngoài khung (web không thanh bên, iPhone không thanh dưới). Không thành hộp thoại | Prototype `shell.js:59` liệt kê `new` ngoài khung; `main.js:291` dựng không khung |
| Q2 | **Một State cho 2 khuôn**: `_ProductGuidedCreateViewState` giữ controller tên, tên TM, SKU, barcode, đơn vị, giá cơ sở, 2 ô %, 2 ô giá thủ công, ghi chú; `FocusNode` SKU, barcode, đơn vị; `ScrollController _webScroll`. Đặt giá trị đầu từ state **một lần** khi tạo; cubit → controller chỉ khi cubit đổi giá trị mà không do người dùng gõ (listener `listenWhen` chuỗi đổi và khác `controller.text` → gán). **Bỏ** controller tạo trong `build` (Q20) và `didUpdateWidget` đồng bộ của từng bước. Rẽ `isWideLayout(context)` ngay dưới `BlocBuilder` | Cả 2 khuôn đều gỡ thân mục khi đổi bước / mục — controller ở thân mục sẽ mất chữ; đổi bề ngang giữ chữ đang gõ |
| Q3 | **Web khung trang** (← `createPageWeb`, `.t2cw*`): `Scaffold(key: wgt_e02_u01_fr01_01, backgroundColor: background)`; trên: thanh như `VAppBar` hiện tại (← `arrowBack` → `_leave()` Q26, tiêu đề "Tạo nhanh sản phẩm" `headingH3` w700, gạch dưới 1 `borderDefault`, cao 57) — dùng `VPageScaffold` **không** được vì nó bó cột 640/720 (`contentMaxWidth`); thân `Row`: cột mục lục `SizedBox(width: 264)` + `Expanded` vùng form; `bottomNavigationBar`: chân (Q6). `SnackBar` của `VToast` nổi trên chân ⇒ toast "nằm trên chân" như prototype (`toast(…, { bottom: 76 })`) | `create.js:323-350`, `t2.css:681-708`; ảnh `proto-create__*-1280` |
| Q4 | **Web cột mục lục** (← `.t2cw-nav*`): nền `surface`, viền phải 1 `borderDefault`, đệm 24/16; "Các mục" `caption` 12/18 w600 `textSecondary` đệm ngang 8 lề dưới 8; dòng (`guided_nav_<i>`, khe 2): `InkWell` đệm 8 bo `VRadius.input` khe 10 canh trên, hover `VColors.neutral150` — dấu tròn 24 (`_SectionMark`, dùng chung với đầu thẻ mục): viền 1 `borderStrong` nền `surface` số `caption` w700 `textSecondary`; xong → viền + chữ `success`, nền `successBg`, icon `check` 14; lỗi → viền `danger` nền `dangerBg` "!" `danger`; đang chọn mà chưa xong / lỗi → nền + viền `primary`, chữ `textInverse`. Cột chữ: tên `bodyDefault` 14/22 w600 (đang chọn → `textBrand`), trạng thái `caption` 12/18 w500 `textSecondary` 1 dòng `ellipsis` (lỗi → `danger`). Dòng đang chọn nền `surfaceBrand`. Cuối cột (đẩy xuống đáy bằng `Spacer`): gạch trên 1 `borderDefault`, đệm 12/8/0, câu mẹo `bodySmall` `textSecondary`. Chạm dòng → `cubit.setStep(i)` (thẻ bên phải đổi, Q5). `Semantics(selected)` dòng đang chọn | `create.js:316-321`, `t2.css:682-701` |
| Q5 | **Web vùng phải — mỗi lần một mục** (người dùng chốt 2026-12-08, câu 5; ← `.t2cw-main`, `.t2cw-form`, `.t2cw-sec`): **chỉ dựng thẻ của `activeStepIndex`** (không còn form dài để cuộn): `SingleChildScrollView(controller: _webScroll)` (chỉ để mục cao như Ảnh / nhóm bổ sung không tràn) → `Align(topCenter)` → `ConstrainedBox(maxWidth: 760)` → đệm 24/32/48 → thẻ (`guided_section_<i>`): viền 1 `borderDefault` bo `VRadius.card` nền `surface`; đầu (đệm 16/20/12, gạch dưới): hàng khe 10 [`_SectionMark` 24, tiêu đề 16/24 w700 `textPrimary`] + phụ đề `bodySmall` `textSecondary` lề 2/0/0/34; thân đệm 16/20/20 (`Stack` cho overlay gợi ý đơn vị). Đổi mục → `_webScroll.jumpTo(0)`. Phụ đề web (khác iPhone): "Tên nội bộ, tên thương mại, SKU, barcode", "Ảnh bìa và ảnh phụ", "Chọn đơn vị gốc để tính giá", "Thiết lập giá cơ sở ban đầu", "Thiết lập cách tính giá bán", nhóm → "Thông tin bổ sung theo nhóm", "Nhắc chính bạn: nguồn hàng, lưu ý riêng...". Tiêu đề mục **không** có số — số nằm trong dấu tròn. Chữ đã gõ giữ khi đổi mục (controller ở State, Q2) | Người dùng chốt; `create.js:322-326`, `t2.css:702-706` |
| Q6 | **Web chân** (← `.t2cw-foot`): đệm 12/32, gạch trên, nền `surface`, `Row(end)` khe 12: `VButton.secondary` "Huỷ" (`btn_guided_cancel`) và `VButton` "Lưu sản phẩm" (`btn_guided_save`), cao 40 rộng tối thiểu 120; đang lưu → "Huỷ" tắt, "Lưu" vòng; `!hasAnyData` → "Lưu" tắt | `create.js:348`, `t2.css:707-708` |
| Q7 | **Web mục đang chọn** (người dùng chốt 2026-12-08, câu 5): `activeStepIndex` chỉ đổi khi **ấn dòng mục lục** hoặc khi lưu báo lỗi ở mục khác (cubit đặt `activeStepIndex` = mục lỗi ⇒ thẻ đổi sang mục đó, dòng "Cần sửa" đỏ). Không tự cuộn, không đổi theo focus. Mở trang: mục 0 | Prototype ca `new`…`note` |
| Q8 | **iPhone khung** (← `createPage`, `.t2cm*`): `Scaffold(key: wgt_e02_u01_fr01_01, backgroundColor: background, resizeToAvoidBottomInset: false)` (giữ: thân tự cộng `viewInsets.bottom`); thân `Column`: `SafeArea(bottom: false)` [thanh trên Q9, dải tiến độ Q10] + `Expanded` vùng cuộn (đệm 20/16/24 + `viewInsets.bottom`, không thanh cuộn); `bottomNavigationBar`: chân (đệm 16, nền `surface`, gạch trên, `SafeArea(top: false)`, `Row(spaceBetween)`). **Trái**: bước > 0 → "‹ Quay lại" (`btn_guided_step_prev`, ← `.t2-skipbtn.t2cm-prev`: cao tối thiểu 40, đệm 0/12/0/4, bo 20, icon `chevronLeft` 20 khe 2, `bodyDefault` w500 `textSecondary`) → `cubit.prevStep()`; bước 0 → trống. **Phải**: bước < cuối → `VButton` "Tiếp" rộng tối thiểu 140 (bước Khung giá `btn_guided_price_band_confirm` → `confirmPriceBandStep`, khoá theo Q25; bước khác `btn_guided_step_next` → `nextStep`); bước cuối → `VButton` "Lưu sản phẩm" rộng tối thiểu 140 (`btn_guided_save_footer`, vòng khi đang lưu, tắt khi `!hasAnyData`). **Không có "Bỏ qua"** (người dùng chốt 2026-12-08, câu 3). Toast `SnackBar` nổi trên chân (prototype `bottom: 122`) | Người dùng chốt; `create.js:253-282`, `t2.css:1168-1193` |
| Q9 | **iPhone thanh trên** (← `.t2cm-bar`): cao 56, đệm 0/8/0/4, nền `surface`, không gạch: ô 48 [`IconButton` `VIcons.arrowBack` `textPrimary`, tooltip "Quay lại" → `_leave()`], tiêu đề "Tạo nhanh sản phẩm" `headingH3` 18/24 w700 lề trái 4 `ellipsis` giãn, nút chữ "Lưu" (`btn_guided_save`: rộng tối thiểu 52 cao 44 đệm 0/12, 15 w700 `textBrand`; `!hasAnyData` → `Opacity(VOpacity.disabled)` + `onPressed: null`; đang lưu → vòng 18 nét 2 `primary` trên nền `VColors.primary100`) → `cubit.submit()`. ← = huỷ, không hỏi (TH-02 SP03-E01, US-02.8 FR-06) | `create.js:288-292`, `t2.css:1169-1174` |
| Q10 | **iPhone dải tiến độ** (← `.t2cm-progress`): đệm 4/16/12, nền `surface`, gạch dưới 1: `Row` khe 4 N ô `Expanded` cao 4 bo `VRadius.pill` — đang ở → `primary`; xong → `VColors.primary300`; lỗi → `VColors.red600` (`danger-500` #B53232); còn lại `VColors.neutral200`. Khe 8, chữ `caption` 12/16 `textSecondary`: **"Bước i/N"** (w700 `textBrand`) + " · Tiếp theo: <tên bước sau>" (bước cuối không có phần sau). Chỉ để xem, **không bấm** | `create.js:265-266`, `t2.css:1175-1183` |
| Q11 | **iPhone thân bước** (← `.t2cm-h`, `.t2cm-d`, `.t2cm-tip`): tiêu đề bước 22/28 w700 `textPrimary` (tên không số); mô tả `bodySmall` 13/20 `textSecondary` lề 4/0/20; nội dung bước; bước 0 thêm hộp mẹo (lề trên 24, đệm 12, bo `VRadius.card`, nền `surfaceBrand`, hàng khe 8 [icon `info` 18 `textBrand`, câu "Chỉ cần tên nội bộ là lưu được. Các mục khác bổ sung sau cũng được." `bodySmall` 13/19 `textBrand`]). Mô tả iPhone: "Tên nội bộ, tên thương mại, SKU, barcode", "Ảnh bìa và ảnh phụ", "Đơn vị gốc để tính tồn/giá. Có thể bổ sung sau.", "Thiết lập giá cơ sở ban đầu", "Thiết lập giá bán của sản phẩm. Bạn có thể chọn cách định giá tự động hoặc nhập thủ công.", nhóm → "k/n trường đã điền", "Nhắc chính bạn: nguồn hàng, lưu ý riêng..." | `create.js:250-251, 260, 274`, `t2.css:1184-1189` |
| Q12 | ~~Màn "Các mục" iPhone~~ — **bỏ** (người dùng chốt 2026-12-08, câu 3): đi giữa các bước chỉ bằng "Quay lại" / "Tiếp"; ← trên thanh trên là thoát (TH-02). Prototype bỏ ca `collapsed`; ca `submitting` / `save-error` vẽ ở bước cuối | Người dùng chốt |
| Q13 | `ProductGuidedCreateCubit.setStep(i)` **chỉ đặt** (bỏ "chạm lại bước đang mở → gập", `product_guided_create_cubit.dart:449-457`); `prevStep()` (có sẵn) cho "Quay lại"; `nextStep()` ở bước cuối **giữ nguyên** (không còn -1 = "không bước nào"; `activeStepIndex` luôn 0…N-1). Lưu / lỗi lưu đứng ở bước hiện tại; lỗi kiểm thì nhảy tới bước lỗi (người dùng chốt câu 4A) | Không còn accordion / màn "Các mục" |
| Q14 | `presentation/utils/product_create_view.dart` (hàm thuần; **review 2026-12-08:** không đặt ở `logic/` vì `logic` không import `presentation` — như F4 Q14): `List<String> createStepTitles(List<CustomFieldGroupConfigDto> groups)` (5 tên cố định + tên nhóm + "Ghi chú"); `bool isUnitCommitted(String baseUnit, {required bool editing})` = có chữ và không đang gõ (← `unitSet`); `List<CreateSectionStatus> createSectionStatus(ProductGuidedCreateState s, {required bool unitCommitted})` với `CreateSectionStatus(String text, CreateSectionTone tone /* none, done, error */)` theo `sectionStatus` (`create.js:305-320`): Nhận diện — `showValidationErrors && !isStep1Valid` hoặc `skuError`/`barcodeError` → ("Cần sửa", error), có tên → (tên, done), không → ("Bắt buộc: tên nội bộ"); Ảnh — ("n ảnh", done) / "Chưa nhập"; Đơn vị — đã chốt → (tên, done) / "Chưa nhập"; Giá cơ sở — chưa chốt ĐVT → "Cần đơn vị cơ sở", `showValidationErrors && baseCostError != null` → ("Cần sửa", error), có giá → (`formatCatalogCurrency(parse)`, done — dấu phẩy "80,000 đ", người dùng chốt ở F4 Q14; prototype vẽ "80.000 đ"), không → "Chưa nhập"; Khung giá — chưa chốt ĐVT → "Cần đơn vị cơ sở", `manualPriceError != null` → ("Cần sửa", error), còn lại (nhãn cách tính "Giá cửa hàng" / "Tự động riêng" / "Thủ công", none); nhóm — **nhóm có lỗi** → ("Cần sửa", error) (prototype đổi cả mọi nhóm khi một nhóm lỗi — sửa theo từng nhóm, **mặc định Claude chọn**), còn lại ("k/n trường đã điền", k > 0 ? done : none); Ghi chú — ("Đã nhập", done) / "Chưa nhập". `({String bold, String rest}) createProgressText({required int active, required List<String> titles})` theo Q10. `String createPercentText(double p)` = `pctShort` (tối đa 2 số lẻ, bỏ số 0 cuối, dấu phẩy: 28 → "28", 12.5 → "12,5", 28.000000000000004 → "28") | `create.js:14-49, 300-320` |
| Q15 | **Mục Nhận diện** (2 khuôn như nhau, ← `stepIdentification`): giữ bố cục hiện có (`VField` + `VFieldLabel` + `VTextField`; "SKU" \| "Barcode" hai cột khe 12 canh trên; nút "Mở sản phẩm "…"" `TextButton.icon`; hai ô gạt chia đôi khe 16, "Bắt buộc hạn dùng" mờ chữ khi chưa bật lô) nhưng dùng controller / `FocusNode` của State (Q2, Q20) và **bỏ** "Bỏ qua / Tiếp" trong thân. Nút quét trong ô Barcode giữ (bấm không làm gì — như prototype, ngoài phạm vi) | `create.js:70-85` |
| Q16 | **Mục Ảnh** (← `stepImages`): `ProductImagePickerPanel` giữ (lưới 3 cột khe 12, ô "Thêm", "Xem gallery", câu gợi ý / "Đã đạt tối đa 8 ảnh."); câu "Chưa có ảnh" **chỉ web** (`compact` → ẩn, iPhone chốt 2026-12-03); câu ảnh lỗi giữ. Ô "Thêm" mở `ProductImageAddSheet.show` (Q18) | `create.js:100-112` |
| Q17 | **Mục Đơn vị cơ sở**: web (← `stepBaseUnit` nhánh web) giữ hiện có — câu mô tả `bodySmall`, khe 12, nhãn `ProductGuidedFields.buildLabel`, `TenantMeasurementUnitSearchField` với `buildInputDecoration` (ô Material cao 40, nền `background`) + overlay gợi ý. iPhone (← nhánh `mobile`, `.t2cm-unitlist`): **không** mô tả / nhãn (đã ở tiêu đề bước); `TenantMeasurementUnitSearchField(useVTextField: true, inlineSuggestions: true)` — tham số mới `inlineSuggestions`: danh sách gợi ý **trong dòng** ngay dưới ô (lề trên 4, đệm dọc 4, viền 1 `borderDefault` bo `VRadius.input`, nền `surface`, bóng `VShadows.e2`; dòng cao tối thiểu 44 đệm 0/12 khe 10: icon `tag` 18 `textMuted` + tên `bodyDefault` `textPrimary`; giữ `dropdownKey`, `dropdown_tenant_measurement_unit_item_<id>`) thay overlay. Hai khuôn: `FocusNode` đơn vị của State (Q24) | `create.js:114-130`, `t2.css:1202-1205` |
| Q18 | **"Thêm ảnh sản phẩm"** — `ProductImageAddSheet.show(context)` trả `ProductImageAddChoice?` (sealed: `ProductImageAddPick(ProductImageSource)`, `ProductImageAddDropped(List<XFile>)`) và rẽ `isWideLayout` (như F4 Q26). **Rộng** (← `imageAddWeb`, `.t2ia*`): `showDialog(builder: VSheetDialog(title: 'Thêm ảnh sản phẩm', child: ProductImageAddWebBody(acceptsDrop: kIsWeb)))`; thân: vùng thả `DropTarget` (desktop_drop, chỉ khi `acceptsDrop`, như F3 Q6) — cột giữa khe 6 đệm 28/16/24, viền đứt 1.5 `borderInput` bo `VRadius.card` nền `VColors.neutral50` (đang kéo qua / hover → viền `primary` nền `surfaceBrand`); tròn 48 nền `surfaceBrand` icon `cloudUpload` 24 `primary` lề dưới 4; "Kéo thả ảnh vào đây" 16/24 w700 (`acceptsDrop == false` → "Thêm ảnh từ máy"); "hoặc" `bodySmall` w500 `textSecondary`; `VButton` "Chọn ảnh từ máy" cao 40 lề trên 4 → `pop(Pick(gallery))`; "Tối đa 8 ảnh cho mỗi sản phẩm." 12/18 w500 `textSecondary` lề trên 8; chạm vùng = bấm nút. Dòng phụ canh giữa lề trên 12 khe 4: "Không có ảnh sẵn?" `bodySmall` w500 `textSecondary` + nút chữ (cao 32 đệm 0/8 bo 6 khe 6, icon `camera` 16, w600 `textBrand`, hover `surfaceBrand`) "Chụp ảnh bằng camera" → `pop(Pick(camera))`. Chân: lề trên 16, gạch trên, đệm trên 16, `VButton.secondary` "Hủy" canh phải cao 40 rộng tối thiểu 96. Thả tệp → `pop(Dropped(files))`. **Hẹp** (← `imageAddSheet(false)`, `.t2-ios-as*`): `showCupertinoModalPopup` + `CupertinoTheme(primaryColor: colors.primary)` + `CupertinoActionSheet(title: Text('Thêm ảnh sản phẩm'), actions: [Chụp ảnh, Chọn từ thư viện, Chọn tệp], cancelButton: CupertinoActionSheetAction(isDefaultAction: true, child: Text('Hủy')))` — kiểu native **chỉ ở sheet này** (người dùng chốt 2026-12-03); Android cũng ra kiểu iOS (chấp nhận). Bỏ 3 ô có icon + dòng phụ ("Dùng camera của thiết bị"…). Người gọi: `ProductImagePickerPanel` (màn tạo, 2 khuôn) và màn Ảnh iPhone / iPad của F3 (`product_images_maintenance_page.dart`) — đổi theo kiểu trả mới; màn F3 chỉ mở hộp này khi `acceptsDrop == false` (iPad) hoặc hẹp nên không bao giờ nhận `Dropped` — `switch` nhánh đó bỏ qua (ghi comment). Cubit thêm `addDroppedImages(List<XFile>)` — **review 2026-12-08: lọc như F3 Q8** (theo `XFile.mimeType` thuộc `{image/jpeg, image/png, image/webp}`, không thì đuôi của `XFile.name` / `path`; bỏ tệp sai loại → một toast "Chỉ nhận ảnh JPG, PNG hoặc WebP."; vượt 8 → "Chỉ được tải lên tối đa 8 ảnh."), lấy tối đa `8 - imageDrafts.length`, đi `_uploadPickedFiles` với content-type đã suy. Hàm lọc dùng chung với `ProductImagesMaintenanceCubit.addFiles` của F3 (tách hàm thuần nếu F3 chưa tách) — không để máy chủ từ chối rồi hiện ô "Lỗi tải" | `create.js:358-377`, `t2.css:710-724, 1232-1241`; ảnh `proto-image-add__default-*` |
| Q19 | **Sửa kèm — tải cấu hình sai bước** (TH-02 5.4 C-01 "mở màn: tải danh mục đơn vị, khung giá cửa hàng, nhóm trường"): `_onStepEntered` tải khung giá cửa hàng ở `stepIndex == 5` (`product_guided_create_cubit.dart:478-484`) — bước Khung giá là chỉ số **4** (bước tồn đã bỏ, chỉ số dồn lên) ⇒ vào nhóm bổ sung đầu tiên lại tải lại khung giá; hiện chạy được chỉ nhờ `initState` của `ProductGuidedStepPriceBands` tự tải. Mới: hàm dựng cubit gọi `loadCustomFieldGroups()`, `loadTenantMeasurementUnits()`, `loadStorePriceRule()`; bỏ `_onStepEntered` và lệnh tải trong `initState` của bước. Test cũ "5. setStep(5) loads store price rule…" viết lại thành "constructor loads store rule, tenant units, custom fields once" | Thấy khi viết plan |
| Q20 | **Sửa kèm — ô Nhận diện tạo controller mỗi lần vẽ**: `ProductGuidedStepIdentification` dựng `TextEditingController(text: …)..selection = end` trong `build` cho 4 ô (`product_guided_step_identification.dart:35-37, 53-55, 73-78, 101-106`) ⇒ mỗi ký tự gõ dựng controller mới (rò bộ nhớ), con trỏ nhảy về cuối khi sửa giữa chữ, bộ gõ tiếng Việt (Telex trên web / bàn phím iOS) mất trạng thái ghép dấu. Mới: controller ở State (Q2) | Thấy khi viết plan |
| Q21 | **Sửa kèm — kiểm trùng mã chỉ khi bấm Enter** (TH-02 US-02.1 FR-02 "Rời ô SKU / barcode → gọi `check_duplicate_product_code`"): hiện chỉ `onSubmitted`. Mới: `FocusNode` SKU / barcode có listener: mất focus và ô có chữ → `cubit.checkDuplicateCodes()` (giữ `onSubmitted`). iPhone bấm "Tiếp" gỡ bước → mất focus → kiểm. **Review 2026-12-08:** bấm ← khi ô SKU đang focus thì trang gỡ cũng làm mất focus — listener chỉ gọi khi `mounted && !cubit.isClosed`; `checkDuplicateCodes` thêm `if (isClosed) return;` sau `await` (không `emit` sau khi đóng → `StateError`) | Thấy khi viết plan |
| Q22 | **Sửa kèm — gửi lại tạo hai sản phẩm** (TH-02 US-02.8 FR-02, AC-03): `ProductRepository.createGuided` sinh `const Uuid().v4()` **mỗi lần gọi** làm `p_idempotency_key` (`product_repository.dart:173, 230`) ⇒ mất mạng sau khi máy chủ đã tạo, bấm "Lưu" lần nữa tạo sản phẩm thứ hai. Mới: `CreateGuidedProductInput.idempotencyKey` (`String?`); cubit sinh `_idempotencyKey = const Uuid().v4()` một lần khi dựng và gửi mọi lần `submit`; repository `final id = input.idempotencyKey ?? const Uuid().v4();` (giữ `p_reference_id` từ `id`). Không đổi RPC (đã kiểm: `create_guided_product` tìm `idempotency_key` trùng và trả sản phẩm đã tạo — migration mới nhất định nghĩa hàm `20260722001_catalog_pending_automatic_price_bands.sql:627-631`) | Thấy khi viết plan |
| Q23 | ~~`jumpSeq`~~ — **bỏ**: web mỗi lần một mục (Q5, Q7) nên không còn cuộn tới mục lỗi; đổi `activeStepIndex` là đủ cho cả 2 khuôn | Người dùng chốt câu 5 |
| Q24 | **Sửa kèm — đơn vị gõ dở được tính là đã có** (prototype sửa 2026-12-06, ca `unit-dropdown`, test `t2.test.mjs:142-143`): mục Giá cơ sở / Khung giá và trạng thái mục lục đọc `unitCommitted = isUnitCommitted(state.baseUnit, editing: _unitFocus.hasFocus)` (State nghe `_unitFocus`) thay `baseUnit.trim().isNotEmpty`; nhãn "Giá cơ sở (<ĐVT>)" chỉ hiện khi đã chốt. Hộp vàng "Cần thiết lập đơn vị cơ sở ở bước trước…" chạm → `setStep(2)` (cả 2 khuôn). Web nay mỗi lần một mục nên lỗi chỉ còn thấy ở trạng thái mục lục ("Giá cơ sở" ghi "h" thay "Cần đơn vị cơ sở" khi ô đơn vị còn focus) | Flutter hiện vẽ "Giá cơ sở (h)" khi vừa gõ "h" |
| Q25 | **Sửa kèm — "Tiếp" bước Khung giá không khoá** (TH-02 **US-02.6 FR-04** "Cửa hàng mà tổ chức chưa có khung giá cửa hàng đang dùng → nút xác nhận bước bị khoá cho tới khi chọn cách khác"): `canConfirmPriceBandStep` / `canConfirmStoreRulePriceBand` có sẵn mà **không nơi nào dùng** (grep 2026-12-08). Mới: iPhone "Tiếp" ở bước 4 tắt khi `unitCommitted && pricingMethod == 'storeRule' && !isStorePriceRuleReady` (gồm cả đang tải); getter-hàm của state `bool canAdvanceFromPriceStep({required bool unitCommitted}) => !unitCommitted || canConfirmStoreRulePriceBand` (`product_guided_create_state.dart`, ở `logic/` để cubit dùng được) dùng chung: nút truyền `unitCommitted` của State trang; `confirmPriceBandStep` truyền `state.baseUnit.trim().isNotEmpty` (ở bước 4 ô đơn vị không còn trên màn nên bằng `unitCommitted`) và trả sớm khi `false` (chưa có ĐVT → luôn đi tiếp, như `nextOff` của prototype; test "không ĐVT + không khung → vẫn sang bước sau"). **Review 2026-12-08:** trước ghi hàm thuần ở `product_create_view.dart` nhưng cubit không biết focus và không import `presentation/`. "Quay lại" và "Lưu" (thanh trên) vẫn bấm được (lưu "Cửa hàng" khi chưa có khung → không tạo khung, KI-22); không kẹt vì FR-04 cho đi tiếp khi chọn cách khác. Web không có "Tiếp" | Prototype sửa theo (Q29), ca `price-store-missing` |
| Q26 | **Sửa kèm — mở thẳng link `/products/items/new` (web) không thoát được**: ← / "Huỷ" gọi `context.pop()` và tạo xong `context.pop(product)` (`product_guided_create_page.dart:47, 65, 70`) — mở bằng địa chỉ / tải lại trang thì không có gì để `pop` (go_router ném "There is nothing to pop"). Mới `_leave()`: `context.canPop() ? context.pop() : context.go('/products/items')`; tạo xong: `canPop` → `pop(created)` (giữ, danh sách tự mở PCC — F1 Q14), không → `go('/products/items/${created.id}', extra: ProductControlCenterRouteArgs(product: created))` | Thấy khi viết plan |
| Q27 | **Sửa kèm — ảnh đang tải trên web hiện ô vỡ**: `ProductImageGridItem` chỉ vẽ `Image.network` khi `localPath` bắt đầu bằng `http`, `Image.file` khi không phải web ⇒ trên web ảnh chưa có `storageKey` (đang tải / lỗi) là icon `broken_image`. Mới: `ProductImageDraft.previewBytes` (`Uint8List?`, chỉ đặt khi `kIsWeb` — bytes đã đọc ở `_uploadPickedFiles`); ô ưu tiên `Image.memory(previewBytes)` | Thấy khi viết plan |
| Q28 | **Nhãn % gọn ở cả 2 khuôn** (sửa kèm web): nhãn thẻ gợi ý "Giá niêm yết gợi ý (+28%)" / "Giá bán sàn gợi ý (+12,5%)" dùng `createPercentText` (Q14) — hiện in `$markupPercent` thẳng ra "(+28.000000000000004%)", "(+35.0%)" (`product_guided_step_price_bands.dart:376-383`). iPhone dùng cùng hàm trong thẻ hai dòng | Prototype iPhone đã sửa 2026-12-03; web sửa theo ở Q29 |
| Q29 | **Sửa prototype 2026-12-08 khi viết plan** (web đã chốt — **báo người dùng**): `create.js` web từ **840** (`WIDE_CREATE`, trước `DESKTOP` 1024; không import `WIDE` của `main.js` vì vòng import), `main.js` nhánh `image-add` dùng `WIDE`; `pricePercentLabel` dùng `pctShort` (Q28); câu mô tả mục Giá cơ sở "Giá cơ sở dùng để tính giá bán gợi ý." (TH-02 🔧 KI-14, US-02.5 FR-01; trước "Nhập giá cơ sở của sản phẩm. Giá này dùng để tính gợi ý giá bán."); iPhone "Tiếp" bước 5 mờ khi "Giá cửa hàng" chưa sẵn (Q25); ghi chú ca `new`, `cost`, `price-store`, `price-store-missing`, `price-custom`, `collapsed` trong `cases.js`; test `t2.test.mjs` thay "Dart double.toString…" bằng "T2-F5: nhãn gợi ý giá gọn" + ca mới "T2-F5 (2026-12-08)". `node --test tests/t2.test.mjs` xanh (14 ca); chụp lại `create` + `image-add` (27 ca × 2 khổ + 3 ảnh 900), 0 lỗi. **Đợt 2 (cùng ngày, theo chốt câu 3 + 5):** iPhone chân "‹ Quay lại | Tiếp" (`.t2cm-prev`, bỏ "Bỏ qua"), bỏ màn "Các mục" và ca `collapsed`, ca `submitting` / `save-error` ở bước cuối; web chỉ vẽ thẻ của mục đang chọn; test cập nhật (14/14 xanh); chụp lại 26 ca × 2 khổ + 3 ảnh 900 | Thống nhất 840 (F1…F4); Q25, Q28 |
| Q30 | **Ô % ("Lãi cơ sở", "Giá sàn") giữ `VNumberField(allowDecimal: true)` và cách đọc hiện có** (`replaceAll(',', '')` bỏ dấu phân cách nghìn mà `VNumberInputFormatter` chèn; dấu thập phân là "."). **Không** dùng `parseMarginInput` của F4 (nhận "12,5" là 12,5 → đọc sai "1,234.5" của ô này) | Đã kiểm `v_number_input_formatter.dart` |
| Q31 | **Mục Giá cơ sở** (← `stepBaseCost`): chưa chốt ĐVT → hộp vàng (Q24); có → câu "Giá cơ sở dùng để tính giá bán gợi ý." (🔧 KI-14) `bodySmall` `textSecondary`, khe 12, nhãn "Giá cơ sở (<ĐVT>)" (`buildLabel`), `VMoneyField` (`input_guided_base_cost`, gợi ý "Nhập giá cơ sở", hậu tố "đ") + lỗi dưới ô. Cubit `submit` đọc giá cơ sở bằng `parseCatalogCurrencyAmount` (như `baseCostError`) thay `double.tryParse(replaceAll(',', ''))` — một cách đọc; cách cũ đọc "80.000" (dán / gõ dấu chấm) thành 80, `parseCatalogCurrencyAmount` bỏ cả "." lẫn "," | `create.js:132-138` |
| Q32 | **Mục Khung giá — web** (← `stepPriceBands` nhánh web): giữ bố cục hiện có (câu mô tả, 3 thẻ cách tính `_buildPricingMethodCard`, "Quy tắc: …", 2 thẻ gợi ý `_buildPricePreviewRow`, 2 ô % hai cột, câu "Nhập tỷ lệ % để xem gợi ý giá.", 2 ô tiền + dòng cảnh báo vàng) **bỏ** "Bỏ qua / Tiếp"; nhãn % theo Q28; khung cửa hàng chưa sẵn → hộp vàng nhỏ (← `warnBox(…, true)`: `bodySmall` w500 `warning`). **iPhone** (← `priceBandsMobile`, `.t2cm-seg`, `.t2cm-rule`, `.t2cm-pricecard`): không câu mô tả (ở tiêu đề bước); `ProductSegmentedChoice(style: ProductSegmentStyle.iphone)` (F4) "Giá cửa hàng" / "Tự động riêng" / "Thủ công" (lệch cao 36 so với 38 của `.t2cm-seg` — chấp nhận, một widget phân đoạn cho cả TH-02); cửa hàng: đang tải → vòng giữa đệm dọc 12; chưa sẵn → khe 16 + hộp vàng nhỏ; sẵn → "Quy tắc: <tên>" `bodySmall` `textSecondary` lề 16/2/8 + thẻ giá (`_CreatePriceCard`: viền bo 12 nền `surface`; 2 dòng đệm 14/16 khe 12 gạch giữa: [hàng chữ "Giá niêm yết gợi ý " `bodyDefault` w600 `textPrimary` + "+28%" w600 `textBrand`; khe 2; "Giá bán chuẩn chưa chiết khấu" `caption` `textSecondary`] \| tiền 17 w700 `textPrimary` số đều); tự động riêng: khe 16, 2 ô % hai cột, khe 16, thẻ giá hoặc câu mờ; thủ công: khe 16, 2 ô tiền hai cột canh trên, khe 12, dòng cảnh báo vàng | `create.js:141-197`, `t2.css:1206-1216` |
| Q33 | **Mục nhóm thông tin bổ sung**: web giữ `ProductCustomFieldInputWidget` mỗi trường đệm dưới 24 (← `stepCustomFields`), bỏ "Bỏ qua / Tiếp". **iPhone** (← `customFieldsMobile`, `.t2cmf*`): `ProductCreateCustomFieldRows` — khối viền bo 12 nền `surface`, dòng cao tối thiểu 52 đệm 4/8/4/16 khe 12 gạch giữa: trái [tên `bodyDefault` 14/20 w500 `textPrimary` + " *" `danger` khi bắt buộc; lỗi → tên `danger` + câu lỗi `caption` 12/17 w500 `danger` dưới tên]; phải theo kiểu — chọn một / ngày: chữ giá trị w600 `textPrimary` hoặc gợi ý ("— Chọn —" / "Chọn ngày") w500 `textMuted` + `chevronRight` 18 `textMuted`, cao 44, chạm → chọn một: `showVBottomSheet(title: <tên trường>)` danh sách lựa chọn (dòng 52, ✓ `primary` ở dòng đang chọn, chạm là chọn + đóng); ngày: `showDatePicker` (như `VDatePicker`) — **mặc định Claude chọn** (prototype chỉ vẽ "chữ + ›"); có / không → `VSwitch`; số / chữ → `TextField` không khung rộng 120 cao 44 canh phải w600, gợi ý "Nhập" w500 `textMuted` (số: bàn phím số, đọc như `ProductCustomFieldInputWidget`). Giá trị dựng `ProductCustomFieldValueInput` giống `ProductCustomFieldInputWidget` (`product_custom_field_input_widget.dart:86-195`) | `create.js:200-232`, `t2.css:1217-1230` |
| Q34 | **Mục Ghi chú** giữ (← `stepNote`: nhãn "Nội dung ghi chú", `VTextArea` 4 dòng tối đa 500 có bộ đếm, khe 8, câu `bodySmall` `textSecondary`) | `create.js:234-237` |
| Q35 | Bỏ: `product_guided_create_body.dart` (accordion), `ProductGuidedFields.buildNavigationButtons`, "Bỏ qua / Tiếp" trong 6 thân bước, trường `priceBandConfigured` (không nơi nào đọc), `_onStepEntered`, `deferPriceBandStep` + `btn_guided_price_band_skip` (không còn "Bỏ qua", câu 3; test "skipping price draft resets it to store rule" xoá theo). Đổi tên / dời 7 thân bước vào `widgets/create/` (`ProductCreateIdentificationSection`, `…ImagesSection`, `…BaseUnitSection`, `…BaseCostSection`, `…PriceBandsSection`, `…CustomFieldsSection`, `…NoteSection`) | Thay bằng khuôn mới |
| Q36 | Tài liệu: TH-02 EP-02 "Tổng quan" (thẻ mở rộng / mỗi bước "Bỏ qua", "Tiếp") viết lại theo 2 bố cục (iPhone mỗi bước một màn, chân "Quay lại | Tiếp", không "Bỏ qua"; web mục lục + một mục); US-02.2 FR-01 (sheet 3 dòng không dòng phụ trên iPhone, hộp thoại kéo thả trên web); US-02.4 và SP03-E05 ghi "(chuyển TH-07 BJ-12 — không có trên SP-03)"; 5.4 C-02, SP03-E10 ("Bỏ qua" → "Quay lại"), SP03-E11 theo bố cục mới; CHECKLIST SP-03 ghi "T2-F5" | Tài liệu khớp code |

## Ảnh

Nguồn: `tools/proto-final/` chụp lại 2026-12-08 sau Q29 (`node tools/capture.mjs create`, `… image-add`: 26 ca × 2 khổ, 0 lỗi; chụp lại sau chốt câu 3 + 5); 900 chụp bằng `&w=900`. Cột Flutter: golden Task 6.

| Ca | Proto 390 | Flutter 390 | Proto 1280 | Flutter 1280 |
|---|---|---|---|---|
| create__new | ![](img/T2-F5/proto-create__new-390.png) | ![](img/T2-F5/flutter-create__new-390.png) | ![](img/T2-F5/proto-create__new-1280.png) | ![](img/T2-F5/flutter-create__new-1280.png) |
| create__filled | ![](img/T2-F5/proto-create__filled-390.png) | ![](img/T2-F5/flutter-create__filled-390.png) | ![](img/T2-F5/proto-create__filled-1280.png) | ![](img/T2-F5/flutter-create__filled-1280.png) |
| create__name-error | ![](img/T2-F5/proto-create__name-error-390.png) | ![](img/T2-F5/flutter-create__name-error-390.png) | ![](img/T2-F5/proto-create__name-error-1280.png) | ![](img/T2-F5/flutter-create__name-error-1280.png) |
| create__duplicate | ![](img/T2-F5/proto-create__duplicate-390.png) | ![](img/T2-F5/flutter-create__duplicate-390.png) | ![](img/T2-F5/proto-create__duplicate-1280.png) | ![](img/T2-F5/flutter-create__duplicate-1280.png) |
| create__images-empty | ![](img/T2-F5/proto-create__images-empty-390.png) | ![](img/T2-F5/flutter-create__images-empty-390.png) | ![](img/T2-F5/proto-create__images-empty-1280.png) | ![](img/T2-F5/flutter-create__images-empty-1280.png) |
| create__images | ![](img/T2-F5/proto-create__images-390.png) | ![](img/T2-F5/flutter-create__images-390.png) | ![](img/T2-F5/proto-create__images-1280.png) | ![](img/T2-F5/flutter-create__images-1280.png) |
| create__images-max | ![](img/T2-F5/proto-create__images-max-390.png) | ![](img/T2-F5/flutter-create__images-max-390.png) | ![](img/T2-F5/proto-create__images-max-1280.png) | ![](img/T2-F5/flutter-create__images-max-1280.png) |
| create__unit | ![](img/T2-F5/proto-create__unit-390.png) | ![](img/T2-F5/flutter-create__unit-390.png) | ![](img/T2-F5/proto-create__unit-1280.png) | ![](img/T2-F5/flutter-create__unit-1280.png) |
| create__unit-dropdown | ![](img/T2-F5/proto-create__unit-dropdown-390.png) | ![](img/T2-F5/flutter-create__unit-dropdown-390.png) | ![](img/T2-F5/proto-create__unit-dropdown-1280.png) | ![](img/T2-F5/flutter-create__unit-dropdown-1280.png) |
| create__cost-no-unit | ![](img/T2-F5/proto-create__cost-no-unit-390.png) | ![](img/T2-F5/flutter-create__cost-no-unit-390.png) | ![](img/T2-F5/proto-create__cost-no-unit-1280.png) | ![](img/T2-F5/flutter-create__cost-no-unit-1280.png) |
| create__cost | ![](img/T2-F5/proto-create__cost-390.png) | ![](img/T2-F5/flutter-create__cost-390.png) | ![](img/T2-F5/proto-create__cost-1280.png) | ![](img/T2-F5/flutter-create__cost-1280.png) |
| create__price-store | ![](img/T2-F5/proto-create__price-store-390.png) | ![](img/T2-F5/flutter-create__price-store-390.png) | ![](img/T2-F5/proto-create__price-store-1280.png) | ![](img/T2-F5/flutter-create__price-store-1280.png) |
| create__price-store-loading | ![](img/T2-F5/proto-create__price-store-loading-390.png) | ![](img/T2-F5/flutter-create__price-store-loading-390.png) | ![](img/T2-F5/proto-create__price-store-loading-1280.png) | ![](img/T2-F5/flutter-create__price-store-loading-1280.png) |
| create__price-store-missing | ![](img/T2-F5/proto-create__price-store-missing-390.png) | ![](img/T2-F5/flutter-create__price-store-missing-390.png) | ![](img/T2-F5/proto-create__price-store-missing-1280.png) | ![](img/T2-F5/flutter-create__price-store-missing-1280.png) |
| create__price-custom-empty | ![](img/T2-F5/proto-create__price-custom-empty-390.png) | ![](img/T2-F5/flutter-create__price-custom-empty-390.png) | ![](img/T2-F5/proto-create__price-custom-empty-1280.png) | ![](img/T2-F5/flutter-create__price-custom-empty-1280.png) |
| create__price-custom | ![](img/T2-F5/proto-create__price-custom-390.png) | ![](img/T2-F5/flutter-create__price-custom-390.png) | ![](img/T2-F5/proto-create__price-custom-1280.png) | ![](img/T2-F5/flutter-create__price-custom-1280.png) |
| create__price-manual | ![](img/T2-F5/proto-create__price-manual-390.png) | ![](img/T2-F5/flutter-create__price-manual-390.png) | ![](img/T2-F5/proto-create__price-manual-1280.png) | ![](img/T2-F5/flutter-create__price-manual-1280.png) |
| create__price-manual-error | ![](img/T2-F5/proto-create__price-manual-error-390.png) | ![](img/T2-F5/flutter-create__price-manual-error-390.png) | ![](img/T2-F5/proto-create__price-manual-error-1280.png) | ![](img/T2-F5/flutter-create__price-manual-error-1280.png) |
| create__price-no-unit | ![](img/T2-F5/proto-create__price-no-unit-390.png) | ![](img/T2-F5/flutter-create__price-no-unit-390.png) | ![](img/T2-F5/proto-create__price-no-unit-1280.png) | ![](img/T2-F5/flutter-create__price-no-unit-1280.png) |
| create__custom-fields | ![](img/T2-F5/proto-create__custom-fields-390.png) | ![](img/T2-F5/flutter-create__custom-fields-390.png) | ![](img/T2-F5/proto-create__custom-fields-1280.png) | ![](img/T2-F5/flutter-create__custom-fields-1280.png) |
| create__custom-fields-error | ![](img/T2-F5/proto-create__custom-fields-error-390.png) | ![](img/T2-F5/flutter-create__custom-fields-error-390.png) | ![](img/T2-F5/proto-create__custom-fields-error-1280.png) | ![](img/T2-F5/flutter-create__custom-fields-error-1280.png) |
| create__note | ![](img/T2-F5/proto-create__note-390.png) | ![](img/T2-F5/flutter-create__note-390.png) | ![](img/T2-F5/proto-create__note-1280.png) | ![](img/T2-F5/flutter-create__note-1280.png) |
| create__no-groups | ![](img/T2-F5/proto-create__no-groups-390.png) | ![](img/T2-F5/flutter-create__no-groups-390.png) | ![](img/T2-F5/proto-create__no-groups-1280.png) | ![](img/T2-F5/flutter-create__no-groups-1280.png) |
| create__submitting | ![](img/T2-F5/proto-create__submitting-390.png) | ![](img/T2-F5/flutter-create__submitting-390.png) | ![](img/T2-F5/proto-create__submitting-1280.png) | ![](img/T2-F5/flutter-create__submitting-1280.png) |
| create__save-error | ![](img/T2-F5/proto-create__save-error-390.png) | ![](img/T2-F5/flutter-create__save-error-390.png) | ![](img/T2-F5/proto-create__save-error-1280.png) | ![](img/T2-F5/flutter-create__save-error-1280.png) |
| image-add__default | ![](img/T2-F5/proto-image-add__default-390.png) | ![](img/T2-F5/flutter-image-add__default-390.png) | ![](img/T2-F5/proto-image-add__default-1280.png) | ![](img/T2-F5/flutter-image-add__default-1280.png) |

Bề ngang khác:

| Ca | Prototype | Flutter |
|---|---|---|
| create__new 900 | ![](img/T2-F5/proto-create__new-900.png) | ![](img/T2-F5/flutter-create__new-900.png) |
| create__price-store 900 | ![](img/T2-F5/proto-create__price-store-900.png) | ![](img/T2-F5/flutter-create__price-store-900.png) |
| image-add__default 900 | ![](img/T2-F5/proto-image-add__default-900.png) | ![](img/T2-F5/flutter-image-add__default-900.png) |

Lệch có chủ đích (ghi khi so ảnh): action sheet iOS vẽ bằng `CupertinoActionSheet` (nền mờ, font hệ thống của Flutter — lệch chữ ≤ 2 px); nút phân đoạn iPhone cao 36 (F4) thay 38; ô ảnh dùng ảnh thật của golden thay ảnh màu của prototype; overlay gợi ý đơn vị web vẽ bằng `OverlayPortal` (vị trí lệch ≤ 4 px); tiền phân cách nghìn bằng **dấu phẩy** ("80,000 đ", người dùng chốt ở F4 Q14) thay dấu chấm của prototype.

## Code prototype (chép nguyên văn)

### Hàm thuần + phần nhỏ + các bước — `app/create.js:14-237`

```js
// ---------------------------------------------------------------- hàm thuần (đối chiếu Dart)

/** Ngưỡng web của màn tạo = WIDE (840) ở main.js — không import main.js (vòng import). T2-F5 2026-12-08: trước dùng DESKTOP 1024. */
const WIDE_CREATE = 840;

/** Phần trăm gọn: tối đa 2 số lẻ, dấu phẩy thập phân ("28", "12,5") — thay double.toString() in cả sai số. */
export const pctShort = (p) => Number(Number(p).toFixed(2)).toLocaleString('de-DE');

/**
 * Nhãn thẻ gợi ý giá web "(+…%)". T2-F5 (2026-12-08, sửa kèm): trước in thẳng double.toString() ("+28.000000000000004%", "+35.0%");
 * nay dùng pctShort như iPhone ("+28%", "+12,5%").
 */
export const pricePercentLabel = (title, percent) => `${title} (+${pctShort(percent)}%)`;

/** ProductGuidedCreateState.stepCount = 6 + số nhóm thông tin bổ sung; tiêu đề bước nhóm i = "${6 + i}. tên", Ghi chú = "${6 + n}. Ghi chú". */
export function stepTitles(groups) {
  return [
    '1. Nhận diện', '2. Ảnh', '3. Đơn vị cơ sở', '4. Giá cơ sở', '5. Khung giá bán',
    ...groups.map((g, i) => `${6 + i}. ${g.name}`),
    `${6 + groups.length}. Ghi chú`,
  ];
}

/** Đơn vị cơ sở đã chốt: có chữ và không còn đang gõ trong ô gợi ý (sửa 2026-12-06: chữ gõ dở không chảy sang bước giá). */
export const unitSet = (s) => !!s.baseUnit.trim() && !s.unitFocus;

/** hasAnyData: tên, tên TM, SKU, barcode, ảnh, ĐVT, giá cơ sở, ghi chú (không xét khung giá, trường bổ sung, ô gạt lô). */
export function hasAnyData(s) {
  return ['name', 'tradeName', 'sku', 'barcode', 'baseUnit', 'baseCost', 'note'].some((k) => (s[k] || '').trim() !== '') || (s.images || []).length > 0;
}

/** _normalize của TenantMeasurementUnitSearchField: bỏ dấu, chữ thường; khớp khi tên chứa từ khoá. */
export function foldUnit(s) {
  return String(s).toLowerCase().normalize('NFD').replace(/[̀-ͯ]/g, '').replace(/đ/g, 'd');
}
export const matchUnits = (units, q) => (q.trim() ? units.filter((u) => foldUnit(u).includes(foldUnit(q.trim()))) : units);

// ---------------------------------------------------------------- phần nhỏ

/** ProductGuidedFields.buildLabel: đệm dưới 4 trái 4, bodySmall **w700 textSecondary** (khác VFieldLabel 14 w600 textPrimary). */
const guidedLabel = (t) => `<span class="t2-glabel">${esc(t)}</span>`;

/** ProductGuidedFields.buildInputDecoration → TextField Material: nền background, viền borderDefault bo 8, đệm 12 / 8 (≈ 40 cao). */
const materialField = ({ value = '', hint = '', focus = false }) => `<span class="t2-mfield${focus ? ' is-focus' : ''}"><input type="text" value="${esc(value)}" placeholder="${esc(hint)}"></span>`;

/** buildNavigationButtons: Row(spaceBetween)[TextButton "Bỏ qua" (bodyDefault textSecondary) | VButton "Tiếp"]; bước cuối không có cả hai. */
const navButtons = ({ skip = true, next = true } = {}) => `<div class="t2-stepnav">${skip ? '<button type="button" class="t2-skipbtn">Bỏ qua</button>' : '<span></span>'}${next ? button('Tiếp') : ''}</div>`;

/** Hộp cảnh báo tự vẽ: đệm 12, nền warningBg, bo 8, viền warning 30%, chữ warning. */
const warnBox = (text, small = false) => `<div class="t2-warnbox${small ? ' t2-warnbox--small' : ''}">${esc(text)}</div>`;

/** VTextField(label: …) legacy = vFieldShell(VFieldLabel + VInput + VFieldError). */
const vtext = (label, { value = '', hint = '', required = false, error = null, suffix = '' } = {}) => field({ label, required, error, control: input({ value, hint, invalid: !!error, suffix }) });

// ---------------------------------------------------------------- các bước

function stepIdentification(s, nav = true) {
  const qr = `<button type="button" class="t2-suffixbtn" aria-label="Quét mã">${icon('qrScan')}</button>`;
  const dup = s.dupName ? `${gap(8)}<button type="button" class="t2-textbtn-icon">${icon('externalLink')}<span>Mở sản phẩm "${esc(s.dupName)}"</span></button>` : '';
  const lot = s.lot;
  return `${vtext('Tên nội bộ', { value: s.name, hint: 'Ví dụ: Amoxicillin 500mg', required: true, error: s.nameError ? 'Tên nội bộ không được bỏ trống' : null })}
    ${gap(12)}${vtext('Tên thương mại', { value: s.tradeName, hint: 'Tên hiển thị cho khách' })}
    ${gap(12)}<div class="t2-row2 t2-row2--start">
      ${vtext('SKU', { value: s.sku, hint: 'Nhập mã SKU', error: s.skuError })}
      ${vtext('Barcode', { value: s.barcode, hint: 'Quét hoặc nhập', error: s.barcodeError, suffix: qr })}
    </div>${dup}
    ${gap(12)}<div class="t2-row2 t2-row2--16">
      <span class="t2-switchpair"><span>Quản lý theo lô</span>${vswitch(lot)}</span>
      <span class="t2-switchpair${lot ? '' : ' is-muted'}"><span>Bắt buộc hạn dùng</span>${vswitch(s.expiry, { disabled: !lot })}</span>
    </div>
    ${nav ? `${gap(16)}${navButtons()}` : ''}`;
}

/**
 * ProductImageGridItem: viền (lỗi danger · ảnh bìa success 2 · còn lại borderDefault 1), bo 12; nhãn "Mặc định" (nền success, chữ 10 w700 trắng,
 * đệm 6 / 3, bo dưới phải 12) góc trên trái; nút × tròn 24 (nền surface, icon 14 textSecondary) cách góc 4.
 * Đang tải: phủ surface 80% + vòng 24 nét 2.5 + "Đang tải" 10 w500 primary. Lỗi: phủ + error_outline 24 + câu lỗi 10 danger.
 */
function imageTile(img) {
  const cls = img.failed ? ' is-failed' : img.cover ? ' is-cover' : '';
  const over = img.uploading ? `<span class="t2-imgtile__over"><span class="t2-spin24"></span><b class="is-primary">Đang tải</b></span>`
    : img.failed ? `<span class="t2-imgtile__over">${icon('error')}<b class="is-danger">${esc(img.failed)}</b></span>` : '';
  const tag = img.cover && !img.failed && !img.uploading ? '<b class="t2-imgtile__tag">Mặc định</b>' : '';
  return `<span class="t2-imgtile${cls}"><img src="${photo(img.hue)}" alt="">${over}${tag}<span class="t2-imgtile__x">${icon('close')}</span></span>`;
}

function stepImages(s, nav = true, mobile = false) {
  const imgs = s.images;
  const max = 8;
  const add = imgs.length < max ? `<span class="t2-imgtile t2-imgtile--add">${icon('plus')}${gap(4)}<b>Thêm</b></span>` : '';
  const hint = imgs.length < max
    ? `<p class="t2-small">Chạm vào ảnh để đặt làm ảnh mặc định. Tối đa ${max} ảnh.</p>`
    : `<p class="t2-small"><b class="t2-warn-b">Đã đạt tối đa ${max} ảnh. </b>Xóa bớt ảnh nếu muốn thêm ảnh mới.</p>`;
  return `<div class="t2-imggrid">${imgs.map(imageTile).join('')}${add}</div>
    ${imgs.length ? `${gap(16)}<button type="button" class="t2-linkbold">Xem gallery</button>` : ''}
    ${gap(16)}${hint}
    ${!imgs.length && !mobile ? `${gap(8)}<p class="t2-caption">Chưa có ảnh</p>` : ''}
    ${imgs.some((i) => i.failed) ? `${gap(8)}<p class="t2-caption">Một số ảnh tải lên thất bại — bạn vẫn có thể lưu sản phẩm với ảnh đã tải thành công.</p>` : ''}
    ${nav ? `${gap(16)}${navButtons()}` : ''}`;
}

/**
 * TenantMeasurementUnitSearchField: overlay ở root (Material elevation 8, bo 8, viền borderDefault), rộng bằng ô, cách 4 phía dưới;
 * đệm 12, cao ≤ 250; dòng: icon sell_outlined 18 + khe 8 + tên bodyDefault, đệm dọc 8. Chỉ hiện khi ô đang focus và có kết quả.
 */
function stepBaseUnit(s, nav = true, mobile = false) {
  const matches = s.unitFocus ? matchUnits(TENANT_UNITS, s.baseUnit) : [];
  if (mobile) {
    // iPhone (chốt Live 2026-12-03): mô tả ở tiêu đề bước, không nhãn lặp; ô VInput 44; gợi ý là danh sách gọn ngay dưới ô (dòng 44).
    const field = input({ value: s.baseUnit, hint: 'Ví dụ: hộp, thùng...' }).replace('class="t2-input', `class="t2-input${s.unitFocus ? ' is-focus' : ''}`);
    return `${field}${matches.length ? `<ul class="t2cm-unitlist">${matches.map((u) => `<li>${icon('tag')}<span>${esc(u)}</span></li>`).join('')}</ul>` : ''}`;
  }
  const drop = matches.length ? `<div class="t2-unitdrop">${matches.map((u) => `<span class="t2-unitdrop__row">${icon('tag')}<span>${esc(u)}</span></span>`).join('')}</div>` : '';
  return `<p class="t2-small">Đơn vị gốc để tính tồn/giá. Có thể bổ sung sau.</p>${gap(12)}
    ${guidedLabel('Đơn vị cơ sở')}<span class="t2-unitwrap">${materialField({ value: s.baseUnit, hint: 'Ví dụ: hộp, thùng...', focus: s.unitFocus })}${drop}</span>
    ${nav ? `${gap(8)}${gap(16)}${navButtons()}` : ''}`;
}

function stepBaseCost(s, nav = true) {
  const tail = nav ? `${gap(16)}${navButtons()}` : '';
  if (!unitSet(s)) return `${warnBox('Cần thiết lập đơn vị cơ sở ở bước trước rồi mới nhập được giá cơ sở.')}${tail}`;
  return `<p class="t2-small">Giá cơ sở dùng để tính giá bán gợi ý.</p>${gap(12)}
    ${guidedLabel(`Giá cơ sở (${s.baseUnit})`)}${input({ value: s.baseCost, hint: 'Nhập giá cơ sở', suffix: suffixText('đ') })}
    ${tail}`;
}

/** _buildPricingMethodCard: đệm dọc 8, bo 12; chọn → nền primary 8% + viền primary 1.5 + chữ bodySmall primary bold; không → surface + borderDefault + textSecondary. */
const methodCards = (m) => `<div class="t2-methods">${[['storeRule', 'Giá cửa hàng'], ['customAuto', 'Tự động riêng'], ['manual', 'Thủ công']].map(([k, l]) => `<button type="button" class="t2-method${m === k ? ' is-on' : ''}">${esc(l)}</button>`).join('')}</div>`;

/** _buildPricePreviewRow: đệm 12, surface, viền borderDefault, bo 12; [tiêu đề bodySmall w700 textSecondary, khe 4, phụ bodySmall textMuted] | giá headingH3 bold primary. */
const previewRow = (title, value, sub) => `<div class="t2-preview"><span><b>${esc(title)}</b>${gap(4)}<span>${esc(sub)}</span></span><strong>${esc(value)}</strong></div>`;
function calculated(base, markup, floor) {
  return `${previewRow(pricePercentLabel('Giá niêm yết gợi ý', markup), money(base * (1 + markup / 100)), 'Giá bán chuẩn chưa chiết khấu')}${gap(8)}${previewRow(pricePercentLabel('Giá bán sàn gợi ý', floor), money(base * (1 + floor / 100)), 'Giá tối thiểu nhân viên được phép bán')}`;
}

function stepPriceBands(s, nav = true, mobile = false) {
  const tail = nav ? `${gap(16)}${navButtons()}` : '';
  if (!unitSet(s)) return `${warnBox('Cần thiết lập đơn vị cơ sở ở bước trước rồi mới nhập được khung giá bán.')}${tail}`;
  const base = Number(String(s.baseCost).replace(/\./g, '')) || 0;
  if (mobile) return priceBandsMobile(s, base);
  let body = '';
  if (s.method === 'storeRule') {
    if (s.ruleLoading) body = '<div class="t2-ruleload"><span class="t2-spin t2-spin--material"></span></div>';
    else if (s.ruleUnavailable) body = warnBox(s.ruleUnavailable, true);
    else body = `<p class="t2-small">Quy tắc: ${esc(s.ruleName)}</p>${gap(12)}${calculated(base, s.ruleList * 100, s.ruleFloor * 100)}`;
  } else if (s.method === 'customAuto') {
    const pct = (label, val) => `<span class="t2-colfield">${guidedLabel(label)}${input({ value: val, suffix: suffixText('%') })}</span>`;
    const ok = s.markup !== '' && s.floorMarkup !== '';
    body = `<div class="t2-row2">${pct('Lãi cơ sở', s.markup)}${pct('Giá sàn', s.floorMarkup)}</div>${gap(16)}
      ${ok ? calculated(base, Number(s.markup), Number(s.floorMarkup)) : '<p class="t2-small t2-small--muted">Nhập tỷ lệ % để xem gợi ý giá.</p>'}`;
  } else {
    const moneyField = (label, val, err) => `<span class="t2-colfield">${guidedLabel(label)}${field({ control: input({ value: val, hint: '0', suffix: suffixText('đ'), invalid: !!err }), error: err })}</span>`;
    body = `<div class="t2-row2 t2-row2--start">${moneyField('Giá niêm yết', s.listPrice, null)}${moneyField('Giá bán sàn', s.floorPrice, s.manualError)}</div>${gap(12)}
      <div class="t2-warnrow">${icon('info')}<span>Giá nhập thủ công sẽ không tự động cập nhật khi giá cơ sở thay đổi.</span></div>`;
  }
  return `<p class="t2-small">Thiết lập giá bán của sản phẩm. Bạn có thể chọn cách định giá tự động hoặc nhập thủ công.</p>${gap(12)}
    ${methodCards(s.method)}${gap(16)}${body}${tail}`;
}

/**
 * Bước 5 iPhone (chốt Live 2026-12-03): mô tả ở tiêu đề bước; cách tính là thanh phân đoạn 3 ô;
 * giá gợi ý trong một thẻ hai dòng [tên + "+n%" xanh, phụ xám | số tiền 17 đậm]. Thủ công giữ hai ô tiền + dòng lưu ý.
 */
function priceBandsMobile(s, base) {
  const seg = `<div class="t2cm-seg" role="radiogroup">${[['storeRule', 'Giá cửa hàng'], ['customAuto', 'Tự động riêng'], ['manual', 'Thủ công']].map(([k, l]) => `<button type="button" class="${s.method === k ? 'is-on' : ''}" role="radio" aria-checked="${s.method === k}">${esc(l)}</button>`).join('')}</div>`;
  const row = (t, p, sub) => `<li><span><b>${esc(t)} <em>+${pctShort(p)}%</em></b><small>${esc(sub)}</small></span><strong>${esc(money(base * (1 + p / 100)))}</strong></li>`;
  const card = (list, floor) => `<ul class="t2cm-pricecard">${row('Giá niêm yết gợi ý', list, 'Giá bán chuẩn chưa chiết khấu')}${row('Giá bán sàn gợi ý', floor, 'Giá tối thiểu nhân viên được phép bán')}</ul>`;
  let body;
  if (s.method === 'storeRule') {
    if (s.ruleLoading) body = '<div class="t2-ruleload"><span class="t2-spin t2-spin--material"></span></div>';
    else if (s.ruleUnavailable) body = `${gap(16)}${warnBox(s.ruleUnavailable, true)}`;
    else body = `<p class="t2cm-rule">Quy tắc: ${esc(s.ruleName)}</p>${card(s.ruleList * 100, s.ruleFloor * 100)}`;
  } else if (s.method === 'customAuto') {
    const pct = (label, val) => `<span class="t2-colfield">${guidedLabel(label)}${input({ value: val, suffix: suffixText('%') })}</span>`;
    const ok = s.markup !== '' && s.floorMarkup !== '';
    body = `${gap(16)}<div class="t2-row2">${pct('Lãi cơ sở', s.markup)}${pct('Giá sàn', s.floorMarkup)}</div>${gap(16)}
      ${ok ? card(Number(s.markup), Number(s.floorMarkup)) : '<p class="t2-small t2-small--muted">Nhập tỷ lệ % để xem gợi ý giá.</p>'}`;
  } else {
    const moneyField = (label, val, err) => `<span class="t2-colfield">${guidedLabel(label)}${field({ control: input({ value: val, hint: '0', suffix: suffixText('đ'), invalid: !!err }), error: err })}</span>`;
    body = `${gap(16)}<div class="t2-row2 t2-row2--start">${moneyField('Giá niêm yết', s.listPrice, null)}${moneyField('Giá bán sàn', s.floorPrice, s.manualError)}</div>${gap(12)}
      <div class="t2-warnrow">${icon('info')}<span>Giá nhập thủ công sẽ không tự động cập nhật khi giá cơ sở thay đổi.</span></div>`;
  }
  return `${seg}${body}`;
}

/** ProductCustomFieldInputWidget: mỗi trường đệm dưới 24. text / number → VTextField(label); chọn một → VSelect(label, "— Chọn —"); có / không → VSwitch(label + " *"); ngày → VDatePicker(label). */
function stepCustomFields(s, group, last, nav = true, mobile = false) {
  const err = s.cfErrors || {};
  if (mobile) return customFieldsMobile(s, group, err);
  const one = (f) => {
    const v = (s.cf || {})[f.name];
    let ctl;
    if (f.type === 'singleSelect') ctl = field({ label: f.name, required: f.required, error: err[f.name], control: select({ value: v, hint: '— Chọn —' }) });
    else if (f.type === 'boolean') ctl = vswitch(!!v, { label: f.name + (f.required ? ' *' : '') });
    else if (f.type === 'date') ctl = field({ label: f.name, required: f.required, control: `<span class="t2-date">${icon('calendar')}<span>${esc(v || 'Chọn ngày')}</span></span>` });
    else ctl = vtext(f.name, { value: v || '', required: f.required, error: err[f.name] });
    return `<div class="t2-cfinput">${ctl}</div>`;
  };
  return `${group.fields.map(one).join('')}${nav ? `${gap(16)}${navButtons({ next: !last })}` : ''}`;
}

/**
 * Bước nhóm thông tin bổ sung trên iPhone (chốt Live 2026-12-03): một khối kiểu Cài đặt iOS, mỗi trường một dòng ≥ 52:
 * tên trái (bắt buộc → " *" đỏ; lỗi → tên đỏ + câu lỗi nhỏ bên dưới), giá trị phải: chọn một / ngày → chữ + ›, số / chữ → ô nhập canh phải, có / không → công tắc.
 */
function customFieldsMobile(s, group, err) {
  const rows = group.fields.map((f) => {
    const v = (s.cf || {})[f.name];
    const e = err[f.name];
    let val;
    if (f.type === 'singleSelect' || f.type === 'date') {
      const ph = f.type === 'date' ? 'Chọn ngày' : '— Chọn —';
      val = `<span class="t2cmf-v${v ? '' : ' is-ph'}">${esc(v || ph)}${icon('chevronRight')}</span>`;
    } else if (f.type === 'boolean') val = `<span class="t2-switch-hit"><span class="t2-switch${v ? ' is-on' : ''}"><i></i></span></span>`;
    else val = `<input class="t2cmf-in" type="text" value="${esc(v || '')}" placeholder="Nhập"${e ? ' aria-invalid="true"' : ''}>`;
    return `<li class="${e ? 'is-invalid' : ''}"><span class="t2cmf-l"><span>${esc(f.name)}${f.required ? '<i> *</i>' : ''}</span>${e ? `<small>${esc(e)}</small>` : ''}</span>${val}</li>`;
  }).join('');
  return `<ul class="t2cmf">${rows}</ul>`;
}

function stepNote(s, nav = true) { // bước cuối không có Bỏ qua / Tiếp
  return `${guidedLabel('Nội dung ghi chú')}${textAreaCounter({ value: s.note, hint: 'Ví dụ: Hàng nhập từ NCC A, khách hay hỏi tên cũ ABC...', lines: 4, max: 500 })}
    ${gap(8)}<p class="t2-small">Ghi chú riêng cho bạn. Không hiển thị cho khách hàng.</p>`;
}
```

### Trang iPhone + trang web + thêm ảnh — `app/create.js:239-364` (sau chốt câu 3 + 5)

```js
// ---------------------------------------------------------------- trang

/**
 * SP-03 iPhone (thiết kế lại, chốt Impeccable Live 2026-12-03 — "mỗi bước một màn"):
 *   thanh tiêu đề ← · "Tạo nhanh sản phẩm" · nút chữ "Lưu" (tắt khi !hasAnyData; đang lưu → vòng xoay);
 *   dải tiến độ N đoạn (xong = xanh, đang làm = xanh đậm, lỗi = đỏ) + "Bước i/N · Tiếp theo: <mục sau>";
 *   thân chỉ một bước: tiêu đề 22 + mô tả + nội dung bước (bước 1 có hộp mẹo "Chỉ cần tên nội bộ là lưu được…");
 *   chân dính "Quay lại" | "Tiếp" (bước 1 không có "Quay lại"; bước cuối "Quay lại" | "Lưu sản phẩm").
 *   T2-F5 (2026-12-08, người dùng chốt): bỏ "Bỏ qua" (thay bằng "Quay lại" về bước trước) và bỏ màn "Các mục"; đi giữa các bước chỉ bằng Quay lại / Tiếp.
 *   Toast nằm trên chân (không đè nút).
 */
const STEP_SUBS = ['Tên nội bộ, tên thương mại, SKU, barcode', 'Ảnh bìa và ảnh phụ', 'Đơn vị gốc để tính tồn/giá. Có thể bổ sung sau.', 'Thiết lập giá cơ sở ban đầu', 'Thiết lập giá bán của sản phẩm. Bạn có thể chọn cách định giá tự động hoặc nhập thủ công.'];
const CREATE_TIP = 'Chỉ cần tên nội bộ là lưu được. Các mục khác bổ sung sau cũng được.';

export function createPage(s, v) {
  if (v.width >= WIDE_CREATE) return createPageWeb(s, v);
  const titles = stepTitles(s.groups).map((t) => t.replace(/^\d+\.\s*/, ''));
  const n = titles.length;
  const status = sectionStatus(s);
  const subs = [...STEP_SUBS, ...s.groups.map((g) => `${g.fields.filter((f) => (s.cf || {})[f.name] != null && (s.cf || {})[f.name] !== '').length}/${g.fields.length} trường đã điền`), 'Nhắc chính bạn: nguồn hàng, lưu ý riêng...'];
  const content = [
    () => stepIdentification(s, false), () => stepImages(s, false, true), () => stepBaseUnit(s, false, true), () => stepBaseCost(s, false), () => stepPriceBands(s, false, true),
    ...s.groups.map((g) => () => stepCustomFields(s, g, true, false, true)), () => stepNote(s, false),
  ];
  const i = s.active;
  const saving = s.submitting;
  const canSave = hasAnyData(s);
  const segs = titles.map((_, k) => `<i class="${k === i ? 'is-on' : status[k][1] ? `is-${status[k][1]}` : ''}"></i>`).join('');
  const progress = `<p><b>Bước ${i + 1}/${n}</b>${i < n - 1 ? ` · Tiếp theo: ${esc(titles[i + 1])}` : ''}</p>`;
  const body = `<h2 class="t2cm-h">${esc(titles[i])}</h2><p class="t2cm-d">${esc(subs[i])}</p><div class="t2cm-form">${content[i]()}</div>${i === 0 ? `<p class="t2cm-tip">${icon('info')}<span>${CREATE_TIP}</span></p>` : ''}`;
  const prev = i > 0 ? `<button type="button" class="t2-skipbtn t2cm-prev">${icon('chevronLeft')}<span>Quay lại</span></button>` : '<span></span>';
  // T2-F5 (2026-12-08, TH-02 US-02.6 FR-04): bước Khung giá chọn "Giá cửa hàng" mà khung cửa hàng chưa sẵn (đang tải / chưa có / tắt) → "Tiếp" mờ
  // tới khi chọn cách khác; vẫn "Quay lại" hoặc "Lưu" trên thanh trên được.
  const nextOff = i === 4 && unitSet(s) && s.method === 'storeRule' && (s.ruleLoading || !!s.ruleUnavailable);
  const next = i < n - 1 ? button('Tiếp', { cls: 't2cm-next', disabled: nextOff }) : button('Lưu sản phẩm', { cls: 't2cm-next', loading: saving, disabled: !canSave });
  const foot = `<div class="t2-stickyfoot t2cm-foot">${prev}${next}</div>`;
  const back = `<button type="button" class="t2-appbar__back" aria-label="Quay lại">${icon('arrowLeft')}</button>`;
  const save = `<button type="button" class="t2cm-save"${!canSave || saving ? ' disabled' : ''}>${saving ? '<span class="t2-spin t2-spin--btn"></span>' : 'Lưu'}</button>`;
  const page = `<div class="t2-page t2-page--create t2cm">
    <header class="t2cm-bar"><span class="t2cm-lead">${back}</span><h1>Tạo nhanh sản phẩm</h1>${save}</header>
    <div class="t2cm-progress"><div class="t2cm-segs" style="grid-template-columns:repeat(${n},1fr)">${segs}</div>${progress}</div>
    <div class="t2cm-scroll"${s.scrollEnd ? ' data-scroll-end' : ''}>${body}</div>
    ${foot}
  </div>`;
  const t = s.toast ? toast(s.toast[0], s.toast[0] === 'danger' ? 'Lỗi' : 'Thành công', s.toast[1], { bottom: 122 }) : '';
  return `<div class="t2-area">${page}${t}</div>`;
}

// ---------------------------------------------------------------- web (≥ 840): mục lục trái + một mục bên phải (chốt Live 2026-11-30; T2-F5 2026-12-08)

const METHOD_LABEL = { storeRule: 'Giá cửa hàng', customAuto: 'Tự động riêng', manual: 'Thủ công' };

/** Trạng thái từng mục cho cột mục lục: [chữ phụ, 'done' | 'error' | '']. Suy từ dữ liệu đang nhập. */
function sectionStatus(s) {
  const filledCf = (g) => g.fields.filter((f) => (s.cf || {})[f.name] != null && (s.cf || {})[f.name] !== '').length;
  const cfErr = Object.keys(s.cfErrors || {}).length > 0;
  return [
    s.nameError || s.skuError || s.barcodeError ? ['Cần sửa', 'error'] : s.name.trim() ? [s.name, 'done'] : ['Bắt buộc: tên nội bộ', ''],
    s.images.length ? [`${s.images.length} ảnh`, 'done'] : ['Chưa nhập', ''],
    unitSet(s) ? [s.baseUnit, 'done'] : ['Chưa nhập', ''],
    !unitSet(s) ? ['Cần đơn vị cơ sở', ''] : s.baseCost ? [`${s.baseCost} đ`, 'done'] : ['Chưa nhập', ''],
    !unitSet(s) ? ['Cần đơn vị cơ sở', ''] : s.manualError ? ['Cần sửa', 'error'] : [METHOD_LABEL[s.method], ''],
    ...s.groups.map((g) => (cfErr ? ['Cần sửa', 'error'] : [`${filledCf(g)}/${g.fields.length} trường đã điền`, filledCf(g) ? 'done' : ''])),
    s.note.trim() ? ['Đã nhập', 'done'] : ['Chưa nhập', ''],
  ];
}

/**
 * SP-03 web: app bar như cũ; thân = cột mục lục 264 (số / ✓ / !, tên mục, trạng thái; mục đang chọn tô Leaf Wash) + vùng phải rộng tối đa 760;
 * T2-F5 (2026-12-08, người dùng chốt): vùng phải chỉ hiện **thẻ của mục đang chọn** (không còn form dài để cuộn); ấn mục ở cột trái → mục đó tô đậm và thẻ đổi.
 * Không Bỏ qua / Tiếp; chân dính "Huỷ" | "Lưu sản phẩm" canh phải.
 */
function createPageWeb(s, v) {
  const titles = stepTitles(s.groups).map((t) => t.replace(/^\d+\.\s*/, ''));
  const subs = ['Tên nội bộ, tên thương mại, SKU, barcode', 'Ảnh bìa và ảnh phụ', 'Chọn đơn vị gốc để tính giá', 'Thiết lập giá cơ sở ban đầu', 'Thiết lập cách tính giá bán',
    ...s.groups.map(() => 'Thông tin bổ sung theo nhóm'), 'Nhắc chính bạn: nguồn hàng, lưu ý riêng...'];
  const body = [(x) => stepIdentification(x, false), (x) => stepImages(x, false), (x) => stepBaseUnit(x, false), (x) => stepBaseCost(x, false), (x) => stepPriceBands(x, false),
    ...s.groups.map((g) => (x) => stepCustomFields(x, g, true, false)), (x) => stepNote(x, false)];
  const status = sectionStatus(s);
  const mark = (i, st) => (st === 'done' ? icon('check') : st === 'error' ? '!' : String(i + 1));
  const nav = titles.map((t, i) => {
    const [txt, st] = status[i];
    return `<a class="t2cw-nav__item${s.active === i ? ' is-on' : ''}${st ? ` is-${st}` : ''}" href="#t2cw-s${i}"${s.active === i ? ' aria-current="step"' : ''}><i>${mark(i, st)}</i><span><b>${esc(t)}</b><small>${esc(txt)}</small></span></a>`;
  }).join('');
  const secs = titles.map((t, i) => {
    if (i !== s.active) return '';
    const st = status[i][1];
    return `<section class="t2cw-sec" id="t2cw-s${i}"><header><h2><i class="${st ? `is-${st}` : ''}">${mark(i, st)}</i>${esc(t)}</h2><p>${esc(subs[i])}</p></header><div class="t2cw-sec__body">${body[i](s)}</div></section>`;
  }).join('');
  const saving = s.submitting;
  const back = `<button type="button" class="t2-appbar__back" aria-label="Quay lại">${icon('arrowLeft')}</button>`;
  const t = s.toast ? toast(s.toast[0], s.toast[0] === 'danger' ? 'Lỗi' : 'Thành công', s.toast[1], { bottom: 76 }) : '';
  return `<div class="t2-area"><div class="t2-page t2-page--create">${appBar('Tạo nhanh sản phẩm', { leading: back })}
    <div class="t2-body t2cw">
      <div class="t2cw-grid">
        <nav class="t2cw-nav" aria-label="Các mục của sản phẩm"><p class="t2cw-nav__head">Các mục</p>${nav}<p class="t2cw-nav__tip">Chỉ cần tên nội bộ là lưu được. Các mục khác bổ sung sau cũng được.</p></nav>
        <div class="t2cw-main"><div class="t2cw-form">${secs}</div></div>
      </div>
      <footer class="t2cw-foot">${button('Huỷ', { variant: 'secondary', disabled: saving })}${button('Lưu sản phẩm', { loading: saving, disabled: !hasAnyData(s) })}</footer>
    </div>
  </div>${t}</div>`;
}

/**
 * iPhone (chốt Live 2026-12-03): dùng action sheet gốc của iOS (UIAlertController .actionSheet) thay sheet tự vẽ:
 * khối lựa chọn bo 14 nền vật liệu mờ, tiêu đề nhỏ xám canh giữa, 3 nút chữ 20 màu tint (xanh thương hiệu) cao 57, vạch ngăn mảnh;
 * khối "Hủy" tách riêng, chữ đậm. Cách lề 8, đáy trên vùng an toàn. Trả cả lớp phủ (không qua adaptiveSheet).
 */
export function imageAddSheet(web = false) {
  if (web) return imageAddWeb();
  const opt = (t) => `<button type="button" class="t2-ios-as__btn">${esc(t)}</button>`;
  return `<div class="sh-scrim sh-scrim--sheet t2-ios-scrim"><section class="t2-ios-as" role="dialog" aria-modal="true" aria-label="Thêm ảnh sản phẩm">
    <div class="t2-ios-as__group"><p class="t2-ios-as__title">Thêm ảnh sản phẩm</p>${opt('Chụp ảnh')}${opt('Chọn từ thư viện')}${opt('Chọn tệp')}</div>
    <button type="button" class="t2-ios-as__cancel">Hủy</button>
  </section></div>`;
}

/**
 * Web (≥ 840, chốt Live 2026-11-30): "Chọn từ thư viện" và "Chọn tệp" cùng mở hộp chọn tệp nên gộp thành một vùng kéo thả
 * (nét đứt, nút "Chọn ảnh từ máy", giới hạn 8 ảnh); "Chụp ảnh" thành link phụ; "Hủy" secondary canh phải ở chân.
 */
function imageAddWeb() {
  return `<div class="t2-imgadd t2ia">
    <label class="t2ia-drop"><span class="t2ia-drop__ic">${icon('cloudUpload')}</span><b>Kéo thả ảnh vào đây</b><span>hoặc</span>${button('Chọn ảnh từ máy')}<small>Tối đa 8 ảnh cho mỗi sản phẩm.</small></label>
    <div class="t2ia-alt"><span>Không có ảnh sẵn?</span><button type="button" class="t2ia-link">${icon('camera')}<span>Chụp ảnh bằng camera</span></button></div>
    <div class="t2ia-foot">${button('Hủy', { variant: 'secondary' })}</div>
```

### Ca → trạng thái — `app/create.js:365-406`

```js
  </div>`;
}

// ---------------------------------------------------------------- ca → trạng thái

const BLANK = {
  name: '', tradeName: '', sku: '', barcode: '', lot: false, expiry: false, nameError: false, skuError: null, barcodeError: null, dupName: '',
  images: [], baseUnit: '', unitFocus: false, baseCost: '', method: 'storeRule', ruleLoading: false, ruleUnavailable: '',
  ruleName: 'Khung giá mặc định', ruleList: 0.28, ruleFloor: 0.14, markup: '', floorMarkup: '', listPrice: '', floorPrice: '', manualError: null,
  groups: CF_GROUPS, cf: {}, cfErrors: {}, note: '', active: 0, submitting: false, toast: null, scrollEnd: false,
};
const FILLED = { ...BLANK, name: 'Amoxicillin 500mg', tradeName: 'Amoxi-Vet 500', sku: 'AMX500', barcode: '8936012345678', lot: true };
const WITH_UNIT = { ...FILLED, baseUnit: 'hộp', baseCost: '80.000' };
const IMGS = [{ hue: 32, cover: true }, { hue: 160 }, { hue: 280, uploading: true }, { hue: 200, failed: 'Lỗi tải' }];

export function createState(state) {
  switch (state) {
    case 'new': return { ...BLANK };
    case 'filled': return { ...FILLED };
    case 'name-error': return { ...BLANK, tradeName: 'Amoxi-Vet 500', nameError: true, toast: ['danger', 'Vui lòng nhập tên nội bộ sản phẩm.'] };
    case 'duplicate': return { ...FILLED, skuError: 'SKU "AMX500" đã được sử dụng', dupName: 'Amoxicillin 500mg (hộp 10 vỉ)' };
    case 'images-empty': return { ...FILLED, active: 1 };
    case 'images': return { ...FILLED, active: 1, images: IMGS };
    case 'images-max': return { ...FILLED, active: 1, images: [32, 160, 280, 200, 12, 50, 120, 300].map((hue, i) => ({ hue, cover: i === 0 })) };
    case 'unit': return { ...FILLED, active: 2 };
    case 'unit-dropdown': return { ...FILLED, active: 2, baseUnit: 'h', unitFocus: true };
    case 'cost-no-unit': return { ...FILLED, active: 3 };
    case 'cost': return { ...WITH_UNIT, active: 3 };
    case 'price-store': return { ...WITH_UNIT, active: 4 };
    case 'price-store-loading': return { ...WITH_UNIT, active: 4, ruleLoading: true };
    case 'price-store-missing': return { ...WITH_UNIT, active: 4, ruleUnavailable: 'Chưa cấu hình khung giá cửa hàng. Vui lòng thiết lập trong Cài đặt sản phẩm.' };
    case 'price-custom-empty': return { ...WITH_UNIT, active: 4, method: 'customAuto' };
    case 'price-custom': return { ...WITH_UNIT, active: 4, method: 'customAuto', markup: '35', floorMarkup: '12.5' };
    case 'price-manual': return { ...WITH_UNIT, active: 4, method: 'manual', listPrice: '120.000', floorPrice: '100.000' };
    case 'price-manual-error': return { ...WITH_UNIT, active: 4, method: 'manual', listPrice: '120.000', floorPrice: '150.000', manualError: 'Giá sàn phải ≤ giá niêm yết', toast: ['danger', 'Giá sàn không được lớn hơn giá niêm yết.'] };
    case 'price-no-unit': return { ...FILLED, active: 4 };
    case 'custom-fields': return { ...WITH_UNIT, active: 5, cf: { 'Dạng bào chế': 'Viên nén', 'Hàm lượng (mg)': '500' } };
    case 'custom-fields-error': return { ...WITH_UNIT, active: 5, cfErrors: { 'Dạng bào chế': 'Trường này là bắt buộc' }, toast: ['danger', 'Vui lòng điền đầy đủ các trường bắt buộc.'] };
    case 'note': return { ...WITH_UNIT, active: 6, note: 'Hàng nhập từ NCC Thú y Sài Gòn.', scrollEnd: true };
    case 'no-groups': return { ...WITH_UNIT, groups: [], active: 5, note: '', scrollEnd: true };
    case 'submitting': return { ...WITH_UNIT, active: 6, submitting: true };
    case 'save-error': return { ...WITH_UNIT, active: 6, toast: ['danger', 'Lỗi hệ thống khi tạo sản phẩm.'] };
```

### Ghép trong `app/main.js:291-297` (sau Q29)

```js
  else if (v.screen === 'create') {
    page = createPage(createState(v.state), v);
  } else if (v.screen === 'image-add') {
    page = createPage(createState('images'), v);
    // iPhone (chốt Live 2026-12-03): action sheet gốc của iOS (imageAddSheet trả cả lớp phủ); web giữ hộp thoại kéo thả.
    overlay = v.width >= WIDE ? sheet(imageAddSheet(true), { title: 'Thêm ảnh sản phẩm' }) : imageAddSheet(false); // T2-F5: từ 840 như màn tạo
  }
```

### CSS (`styles/t2.css`, số dòng ở comment)

```css
/* t2.css:26-26 */
.t2-body2 { margin: 0; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 500; color: var(--c45-v2-text-secondary); }

/* t2.css:230-231 */
.t2-small--muted { color: var(--c45-v2-text-muted); }
.t2-caption { margin: 0; font-size: var(--sh-fs-xs); line-height: 18px; font-weight: 600; color: var(--c45-v2-text-secondary); }

/* t2.css:268-336 */
.t2-btnrow16 { display: grid; grid-template-columns: 1fr 1fr; gap: var(--c45-v2-space-4); }

/* ================================================ SP-03 tạo nhanh */
.t2-create { flex: 1; min-height: 0; display: flex; flex-direction: column; }
.t2-create__scroll { flex: 1; min-height: 0; overflow-y: auto; display: flex; flex-direction: column; padding: var(--c45-v2-space-4); }
.t2-stickyfoot { flex: 0 0 auto; padding: var(--c45-v2-space-4); background: var(--c45-v2-surface-default); border-top: 1px solid var(--c45-v2-border-default); }
.sh-app[data-device="iphone"] .t2-stickyfoot { padding-bottom: calc(var(--c45-v2-space-4) + 34px); }
/* ListTile M3: cao ≥ 72, đệm 16 / 24, khe 16 */
.t2-steptile { display: flex; align-items: center; gap: 16px; width: 100%; min-height: 72px; padding: 8px 24px 8px 16px; border: 0; background: transparent; text-align: left; cursor: pointer; }
.t2-steptile__text { flex: 1; min-width: 0; display: flex; flex-direction: column; }
.t2-steptile__text b { font-size: var(--sh-fs-md); line-height: 22px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t2-steptile__text span { font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t2-steptile__chev { display: grid; font-size: 24px; color: var(--c45-v2-text-secondary); }
.t2-stepbody { display: flex; flex-direction: column; padding: var(--c45-v2-space-4); }
.t2-stepnav { display: flex; align-items: center; justify-content: space-between; }
.t2-skipbtn { min-height: 40px; padding: 0 12px; border: 0; border-radius: 20px; background: transparent; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 500; color: var(--c45-v2-text-secondary); cursor: pointer; }
.t2-row2 { display: grid; grid-template-columns: 1fr 1fr; gap: var(--c45-v2-space-3); align-items: center; }
.t2-row2--start { align-items: start; }
.t2-row2--16 { gap: var(--c45-v2-space-4); }
.t2-switchpair { display: flex; align-items: center; min-width: 0; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 500; color: var(--c45-v2-text-primary); }
.t2-switchpair > span:first-child { flex: 1; min-width: 0; }
.t2-switchpair.is-muted > span:first-child { color: var(--c45-v2-text-secondary); }
.t2-suffixbtn { display: grid; place-items: center; width: 40px; height: 40px; margin-right: -10px; padding: 0; border: 0; border-radius: 20px; background: transparent; color: var(--c45-v2-action-primary-default); font-size: 24px; cursor: pointer; }
.t2-textbtn-icon { align-self: flex-start; display: inline-flex; align-items: center; gap: 8px; min-height: 40px; padding: 0 16px 0 12px; border: 0; border-radius: 20px; background: transparent; color: var(--c45-v2-action-primary-default); font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; cursor: pointer; }
.t2-textbtn-icon .icon { font-size: 16px; }
.t2-glabel { display: block; margin-bottom: 4px; padding-left: 4px; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 700; color: var(--c45-v2-text-secondary); }
.t2-mfield { display: flex; align-items: center; height: 40px; padding: 0 12px; border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-button); background: var(--c45-v2-surface-canvas); }
.t2-mfield.is-focus { border-color: var(--c45-v2-action-primary-default); }
.t2-mfield input { flex: 1; min-width: 0; padding: 0; border: 0; outline: 0; background: transparent; font: inherit; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 500; color: var(--c45-v2-text-primary); }
.t2-mfield input::placeholder { color: var(--c45-v2-text-muted); }
.t2-unitwrap { position: relative; display: block; }
.t2-unitdrop { position: absolute; z-index: 20; top: calc(100% + 4px); left: 0; right: 0; max-height: 250px; overflow: auto; padding: 12px; border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-input); background: var(--c45-v2-surface-default); box-shadow: 0 5px 5px -3px rgb(0 0 0 / .2), 0 8px 10px 1px rgb(0 0 0 / .14), 0 3px 14px 2px rgb(0 0 0 / .12); }
.t2-unitdrop__row { display: flex; align-items: center; gap: 8px; padding: 8px 0; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 500; color: var(--c45-v2-text-primary); }
.t2-unitdrop__row .icon { font-size: 18px; }
.t2-warnbox { padding: 12px; border: 1px solid rgb(147 90 10 / .3); border-radius: var(--c45-v2-radius-input); background: var(--c45-v2-surface-warning); font-size: var(--sh-fs-md); line-height: 22px; font-weight: 500; color: var(--c45-v2-text-warning); cursor: pointer; }
.t2-warnbox--small { font-size: var(--sh-fs-sm); line-height: 20px; cursor: default; }
.t2-warnrow { display: flex; align-items: center; gap: 8px; padding: 8px; border: 1px solid rgb(147 90 10 / .3); border-radius: var(--c45-v2-radius-card); background: var(--c45-v2-surface-warning); font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-warning); }
.t2-warnrow .icon { flex: 0 0 auto; font-size: 16px; }
.t2-methods { display: grid; grid-template-columns: 1fr 1fr 1fr; gap: var(--c45-v2-space-2); }
.t2-method { padding: 8px 0; border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-card); background: var(--c45-v2-surface-default); font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 400; color: var(--c45-v2-text-secondary); cursor: pointer; }
.t2-method.is-on { border: 1.5px solid var(--c45-v2-action-primary-default); background: rgb(47 122 58 / .08); font-weight: 700; color: var(--c45-v2-action-primary-default); }
.t2-ruleload { display: grid; place-items: center; padding: 12px 0; }
.t2-preview { display: flex; align-items: center; gap: 8px; padding: 12px; border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-card); background: var(--c45-v2-surface-default); }
.t2-preview > span { flex: 1; min-width: 0; display: flex; flex-direction: column; }
.t2-preview > span > b { font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 700; color: var(--c45-v2-text-secondary); overflow-wrap: anywhere; }
.t2-preview > span > span { font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-muted); }
.t2-preview strong { flex: 0 0 auto; font-size: var(--sh-fs-h3); line-height: 26px; font-weight: 700; color: var(--c45-v2-action-primary-default); }
.t2-colfield { display: flex; flex-direction: column; min-width: 0; }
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
.t2-imgadd { display: flex; flex-direction: column; padding: var(--c45-v2-space-4); }

/* t2.css:681-724 */
/* ================================================ SP-03 web: mục lục trái + form một trang (create.js createPageWeb, chốt Live 2026-11-30) */
.t2cw { background: var(--c45-v2-surface-canvas); }
.t2cw-grid { flex: 1; min-height: 0; display: grid; grid-template-columns: 264px minmax(0, 1fr); }
.t2cw-nav { display: flex; flex-direction: column; gap: 2px; padding: 24px 16px; border-right: 1px solid var(--c45-v2-border-default); background: var(--c45-v2-surface-default); overflow-y: auto; }
.t2cw-nav__head { margin: 0 0 8px; padding: 0 8px; font-size: var(--sh-fs-xs); line-height: 18px; font-weight: 600; color: var(--c45-v2-text-secondary); }
.t2cw-nav__item { display: flex; align-items: flex-start; gap: 10px; padding: 8px; border-radius: var(--c45-v2-radius-input); text-decoration: none; color: var(--c45-v2-text-primary); }
.t2cw-nav__item:hover { background: var(--c45-v2-neutral-150); }
.t2cw-nav__item > i, .t2cw-sec h2 i { flex: 0 0 auto; display: grid; place-items: center; width: 24px; height: 24px; border: 1px solid var(--c45-v2-border-strong); border-radius: 50%; background: var(--c45-v2-surface-default); font-style: normal; font-size: var(--sh-fs-xs); line-height: 1; font-weight: 700; color: var(--c45-v2-text-secondary); }
.t2cw-nav__item > i svg, .t2cw-sec h2 i svg { width: 14px; height: 14px; }
.t2cw-nav__item > span { min-width: 0; display: flex; flex-direction: column; }
.t2cw-nav__item b { font-size: var(--sh-fs-md); line-height: 22px; font-weight: 600; }
.t2cw-nav__item small { overflow: hidden; text-overflow: ellipsis; white-space: nowrap; font-size: var(--sh-fs-xs); line-height: 18px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t2cw-nav__item.is-done > i, .t2cw-sec h2 i.is-done { border-color: var(--c45-v2-border-success); background: var(--c45-v2-surface-success); color: var(--c45-v2-text-success); }
.t2cw-nav__item.is-error > i, .t2cw-sec h2 i.is-error { border-color: var(--c45-v2-border-danger); background: var(--c45-v2-surface-danger); color: var(--c45-v2-text-danger); }
.t2cw-nav__item.is-error small { color: var(--c45-v2-text-danger); }
.t2cw-nav__item.is-on { background: var(--c45-v2-surface-brand); }
.t2cw-nav__item.is-on b { color: var(--c45-v2-text-brand); }
.t2cw-nav__item.is-on:not(.is-done):not(.is-error) > i { border-color: var(--c45-v2-action-primary-default); background: var(--c45-v2-action-primary-default); color: var(--c45-v2-surface-default); }
.t2cw-nav__tip { margin: auto 0 0; padding: 12px 8px 0; border-top: 1px solid var(--c45-v2-border-default); font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t2cw-main { min-height: 0; overflow-y: auto; }
.t2cw-form { max-width: 760px; margin: 0 auto; padding: 24px 32px 48px; display: flex; flex-direction: column; gap: 16px; }
.t2cw-sec { border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-card); background: var(--c45-v2-surface-default); }
.t2cw-sec > header { padding: 16px 20px 12px; border-bottom: 1px solid var(--c45-v2-border-default); }
.t2cw-sec h2 { display: flex; align-items: center; gap: 10px; margin: 0; font-size: 16px; line-height: 24px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t2cw-sec > header p { margin: 2px 0 0 34px; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t2cw-sec__body { position: relative; display: flex; flex-direction: column; padding: 16px 20px 20px; }
.t2cw-foot { flex: 0 0 auto; display: flex; justify-content: flex-end; gap: 12px; padding: 12px 32px; border-top: 1px solid var(--c45-v2-border-default); background: var(--c45-v2-surface-default); }
.t2cw-foot .t2-btn { height: 40px; min-width: 120px; }

/* ================================================ Thêm ảnh sản phẩm — web: vùng kéo thả (create.js imageAddWeb, chốt Live 2026-11-30) */
.t2ia-drop { display: flex; flex-direction: column; align-items: center; gap: 6px; padding: 28px 16px 24px; border: 1.5px dashed var(--c45-v2-border-input); border-radius: var(--c45-v2-radius-card); background: var(--c45-v2-neutral-50); text-align: center; cursor: pointer; transition: background-color .12s ease-out, border-color .12s ease-out; }
.t2ia-drop:hover { border-color: var(--c45-v2-action-primary-default); background: var(--c45-v2-surface-brand); }
.t2ia-drop__ic { display: grid; place-items: center; width: 48px; height: 48px; margin-bottom: 4px; border-radius: 50%; background: var(--c45-v2-surface-brand); color: var(--c45-v2-action-primary-default); }
.t2ia-drop__ic svg { width: 24px; height: 24px; }
.t2ia-drop b { font-size: 16px; line-height: 24px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t2ia-drop > span:not(.t2ia-drop__ic) { font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t2ia-drop .t2-btn { height: 40px; margin-top: 4px; }
.t2ia-drop small { margin-top: 8px; font-size: var(--sh-fs-xs); line-height: 18px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t2ia-alt { display: flex; align-items: center; justify-content: center; gap: 4px; margin-top: 12px; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t2ia-link { display: inline-flex; align-items: center; gap: 6px; height: 32px; padding: 0 8px; border: 0; border-radius: 6px; background: none; font: inherit; font-weight: 600; color: var(--c45-v2-text-brand); cursor: pointer; }
.t2ia-link:hover { background: var(--c45-v2-surface-brand); }
.t2ia-link svg { width: 16px; height: 16px; }
.t2ia-foot { display: flex; justify-content: flex-end; margin-top: 16px; padding-top: 16px; border-top: 1px solid var(--c45-v2-border-default); }
.t2ia-foot .t2-btn { height: 40px; min-width: 96px; }

/* t2.css:1168-1241 */
/* ---------------------------------------------------------------- SP-03 iPhone (chốt Impeccable Live 2026-12-03: mỗi bước một màn) */
.t2cm .t2cm-bar { flex: 0 0 auto; display: flex; align-items: center; height: 56px; padding: 0 8px 0 4px; background: var(--c45-v2-surface-default); }
.t2cm .t2cm-lead { display: grid; place-items: center; width: 48px; }
.t2cm h1 { flex: 1; min-width: 0; margin: 0 0 0 4px; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; font-size: var(--sh-fs-h3); line-height: 24px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t2cm .t2cm-save { display: grid; place-items: center; min-width: 52px; height: 44px; padding: 0 12px; border: 0; background: none; font: inherit; font-size: 15px; font-weight: 700; color: var(--c45-v2-text-brand); cursor: pointer; }
.t2cm .t2cm-save:disabled { opacity: var(--c45-v2-opacity-disabled); cursor: default; }
.t2cm .t2cm-save .t2-spin { border-color: var(--c45-v2-primary-150); border-top-color: currentColor; }
.t2cm .t2cm-progress { flex: 0 0 auto; padding: 4px var(--c45-v2-space-4) 12px; background: var(--c45-v2-surface-default); border-bottom: 1px solid var(--c45-v2-border-default); }
.t2cm .t2cm-segs { display: grid; gap: 4px; }
.t2cm .t2cm-segs i { height: 4px; border-radius: var(--c45-v2-radius-pill); background: var(--c45-v2-neutral-200); }
.t2cm .t2cm-segs i.is-done { background: var(--c45-v2-primary-300); }
.t2cm .t2cm-segs i.is-error { background: var(--c45-v2-danger-500); }
.t2cm .t2cm-segs i.is-on { background: var(--c45-v2-action-primary-default); }
.t2cm .t2cm-progress p { margin: 8px 0 0; font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-secondary); }
.t2cm .t2cm-progress b { color: var(--c45-v2-text-brand); font-weight: 700; }
.t2cm .t2cm-scroll { flex: 1; min-height: 0; overflow-y: auto; scrollbar-width: none; padding: 20px var(--c45-v2-space-4) 24px; }
.t2cm .t2cm-scroll::-webkit-scrollbar { display: none; }
.t2cm .t2cm-h { margin: 0; font-size: 22px; line-height: 28px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t2cm .t2cm-d { margin: 4px 0 20px; font-size: var(--sh-fs-sm); line-height: 20px; color: var(--c45-v2-text-secondary); }
.t2cm .t2cm-form { display: flex; flex-direction: column; }
.t2cm .t2cm-tip { display: flex; gap: 8px; margin: 24px 0 0; padding: 12px; border-radius: var(--c45-v2-radius-card); background: var(--c45-v2-surface-brand); font-size: var(--sh-fs-sm); line-height: 19px; color: var(--c45-v2-text-brand); }
.t2cm .t2cm-tip svg { flex: 0 0 18px; margin-top: 1px; font-size: 18px; }
.t2cm .t2cm-foot { display: flex; align-items: center; justify-content: space-between; }
.t2cm .t2cm-next { min-width: 140px; }
.t2cm .t2cm-prev { display: inline-flex; align-items: center; gap: 2px; padding: 0 12px 0 4px; } /* T2-F5: "Quay lại" thay "Bỏ qua" */
.t2cm .t2cm-prev svg { font-size: 20px; }
.t2cm .t2cm-list { margin: 0; padding: 0; list-style: none; border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-card); background: var(--c45-v2-surface-default); overflow: hidden; }
.t2cm .t2cm-row { display: flex; align-items: center; gap: 12px; min-height: 60px; padding: 8px 14px; cursor: pointer; }
.t2cm .t2cm-row + .t2cm-row { border-top: 1px solid var(--c45-v2-border-default); }
.t2cm .t2cm-num { display: grid; place-items: center; flex: 0 0 28px; width: 28px; height: 28px; border: 1.5px solid var(--c45-v2-border-strong); border-radius: var(--c45-v2-radius-pill); font-style: normal; font-size: var(--sh-fs-sm); font-weight: 700; color: var(--c45-v2-text-secondary); }
.t2cm .t2cm-row.is-done .t2cm-num { border-color: var(--c45-v2-action-primary-default); background: var(--c45-v2-action-primary-default); color: var(--c45-v2-text-inverse); font-size: 16px; }
.t2cm .t2cm-row.is-error .t2cm-num { border-color: var(--c45-v2-danger-500); background: var(--c45-v2-surface-danger); color: var(--c45-v2-text-danger); }
.t2cm .t2cm-row__t { flex: 1; min-width: 0; display: flex; flex-direction: column; }
.t2cm .t2cm-row__t b { font-size: var(--sh-fs-md); line-height: 20px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t2cm .t2cm-row__t small { overflow: hidden; text-overflow: ellipsis; white-space: nowrap; font-size: var(--sh-fs-xs); line-height: 17px; color: var(--c45-v2-text-secondary); }
.t2cm .t2cm-row.is-error small { color: var(--c45-v2-text-danger); }
.t2cm .t2cm-chev { display: grid; font-size: 20px; color: var(--c45-v2-text-muted); }
.t2cm .t2-input.is-focus { border-color: var(--c45-v2-action-primary-default); box-shadow: 0 0 0 3px var(--c45-v2-surface-success); }
.t2cm .t2cm-unitlist { margin: 4px 0 0; padding: 4px 0; list-style: none; border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-input); background: var(--c45-v2-surface-default); box-shadow: var(--c45-v2-elevation-e2); }
.t2cm .t2cm-unitlist li { display: flex; align-items: center; gap: 10px; min-height: 44px; padding: 0 12px; font-size: var(--sh-fs-md); color: var(--c45-v2-text-primary); }
.t2cm .t2cm-unitlist svg { font-size: 18px; color: var(--c45-v2-text-muted); }
.t2cm .t2cm-seg { display: grid; grid-template-columns: repeat(3, 1fr); gap: 2px; padding: 3px; border-radius: 10px; background: var(--c45-v2-neutral-150); }
.t2cm .t2cm-seg button { height: 38px; border: 0; border-radius: var(--c45-v2-radius-input); background: transparent; font: inherit; font-size: var(--sh-fs-sm); font-weight: 600; color: var(--c45-v2-text-secondary); cursor: pointer; }
.t2cm .t2cm-seg button.is-on { background: var(--c45-v2-surface-default); color: var(--c45-v2-text-primary); box-shadow: var(--c45-v2-elevation-e1); }
.t2cm .t2cm-rule { margin: 16px 2px 8px; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
.t2cm .t2cm-pricecard { margin: 0; padding: 0; list-style: none; border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-card); background: var(--c45-v2-surface-default); }
.t2cm .t2cm-pricecard li { display: flex; align-items: center; justify-content: space-between; gap: 12px; padding: 14px 16px; }
.t2cm .t2cm-pricecard li + li { border-top: 1px solid var(--c45-v2-border-default); }
.t2cm .t2cm-pricecard span { display: flex; flex-direction: column; gap: 2px; min-width: 0; }
.t2cm .t2cm-pricecard b { font-size: var(--sh-fs-md); font-weight: 600; color: var(--c45-v2-text-primary); }
.t2cm .t2cm-pricecard em { font-style: normal; font-weight: 600; color: var(--c45-v2-text-brand); }
.t2cm .t2cm-pricecard small { font-size: var(--sh-fs-xs); color: var(--c45-v2-text-secondary); }
.t2cm .t2cm-pricecard strong { flex: 0 0 auto; font-size: 17px; font-weight: 700; color: var(--c45-v2-text-primary); font-variant-numeric: tabular-nums; }
.t2cm .t2cmf { margin: 0; padding: 0; list-style: none; border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-card); background: var(--c45-v2-surface-default); }
.t2cm .t2cmf li { display: flex; align-items: center; justify-content: space-between; gap: 12px; min-height: 52px; padding: 4px 8px 4px 16px; }
.t2cm .t2cmf li + li { border-top: 1px solid var(--c45-v2-border-default); }
.t2cm .t2cmf-l { display: flex; flex-direction: column; min-width: 0; font-size: var(--sh-fs-md); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-primary); }
.t2cm .t2cmf-l i { display: inline; font-style: normal; color: var(--c45-v2-text-danger); }
.t2cm .t2cmf-l small { font-size: var(--sh-fs-xs); line-height: 17px; font-weight: 500; color: var(--c45-v2-text-danger); }
.t2cm .t2cmf li.is-invalid .t2cmf-l { color: var(--c45-v2-text-danger); }
.t2cm .t2cmf-v { flex: 0 0 auto; display: inline-flex; align-items: center; gap: 2px; min-height: 44px; font-size: var(--sh-fs-md); font-weight: 600; color: var(--c45-v2-text-primary); }
.t2cm .t2cmf-v.is-ph { font-weight: 500; color: var(--c45-v2-text-muted); }
.t2cm .t2cmf-v svg { font-size: 18px; color: var(--c45-v2-text-muted); }
.t2cm .t2cmf-in { flex: 0 0 auto; width: 120px; height: 44px; padding: 0 8px; border: 0; outline: 0; background: transparent; font: inherit; font-size: var(--sh-fs-md); font-weight: 600; text-align: right; color: var(--c45-v2-text-primary); }
.t2cm .t2cmf-in::placeholder { font-weight: 500; color: var(--c45-v2-text-muted); }

/* ---------------------------------------------------------------- iOS action sheet gốc (SP-03 "Thêm ảnh sản phẩm" iPhone, chốt 2026-12-03) */
.t2-ios-scrim { background: rgb(0 0 0 / 0.2); }
.t2-ios-as { width: 100%; padding: 0 8px calc(8px + 34px); display: flex; flex-direction: column; gap: 8px; font-family: -apple-system, BlinkMacSystemFont, "SF Pro Text", system-ui, sans-serif; }
.t2-ios-as__group { display: flex; flex-direction: column; border-radius: 14px; background: rgb(249 249 249 / 0.82); -webkit-backdrop-filter: blur(20px) saturate(180%); backdrop-filter: blur(20px) saturate(180%); overflow: hidden; }
.t2-ios-as__title { margin: 0; padding: 14px 16px; font-size: 13px; line-height: 18px; font-weight: 600; text-align: center; color: rgb(60 60 67 / 0.6); box-shadow: inset 0 -0.5px 0 rgb(60 60 67 / 0.29); }
.t2-ios-as__btn, .t2-ios-as__cancel { height: 57px; border: 0; font-family: inherit; font-size: 20px; line-height: 25px; letter-spacing: -0.02em; color: var(--c45-v2-action-primary-default); cursor: pointer; }
.t2-ios-as__btn { background: transparent; font-weight: 400; }
.t2-ios-as__btn + .t2-ios-as__btn { box-shadow: inset 0 0.5px 0 rgb(60 60 67 / 0.29); }
.t2-ios-as__btn:active { background: rgb(0 0 0 / 0.06); }
.t2-ios-as__cancel { border-radius: 14px; background: #fff; font-weight: 600; }
```

### Token CSS → Flutter (thêm vào bảng T2-F1…F4)

| CSS | Flutter |
|---|---|
| `action-primary-default` #2F7A3A | `colors.primary` |
| `primary-300` #8DCB96 (đoạn tiến độ xong) | `VColors.primary300` |
| `primary-150` #DCEFDE (vòng "Lưu" đang lưu) | `VColors.primary100` (gần nhất; DS không có 150) |
| `neutral-200` #E5E8EB (đoạn tiến độ chưa làm) | `VColors.neutral200` |
| `neutral-150` (hover dòng mục lục, nền phân đoạn) | `VColors.neutral150` |
| `neutral-50` (nền vùng thả) | `VColors.neutral50` |
| `danger-500` / `border-danger` #B53232 | `VColors.red600` / `colors.danger` |
| `surface-danger` | `colors.dangerBg` |
| `border-success`, `text-success` / `surface-success` | `colors.success` / `colors.successBg` |
| `surface-brand`, `text-brand`, `border-brand` | `colors.surfaceBrand`, `colors.textBrand`, `colors.borderBrand` |
| `border-input` #868E98 (viền đứt vùng thả) | `colors.borderInput` |
| `border-strong` | `colors.borderStrong` |
| `text-inverse` | `colors.textInverse` |
| `surface-warning`, `text-warning`, viền `rgb(147 90 10 / .3)` | `colors.warningBg`, `colors.warning`, `colors.warning.withValues(alpha: .3)` |
| `radius-card` 12 / `radius-input` 8 / `radius-button` 8 / `radius-pill` | `VRadius.card` / `VRadius.input` / `VRadius.button` / `VRadius.pill` |
| `elevation-e1` / `e2` | `VShadows.e1` / `VShadows.e2` |
| `opacity-disabled` | `VOpacity.disabled` |
| `--sh-fs-xs` 12 / `-sm` 13 / `-md` 14 / `-h3` 18 | `VTypography.caption` / `bodySmall` / `bodyDefault` / `headingH3` (đổi `fontWeight`, `height` theo CSS) |
| 22/28 w700 (tiêu đề bước iPhone), 16/24 w700 (tiêu đề mục web), 17 w700 (tiền thẻ giá), 15 w700 (nút "Lưu") | `TextStyle` tự đặt, comment `// t2.css:<dòng>` |

### Ánh xạ phần tử → Flutter

| Prototype | Flutter |
|---|---|
| `createPage` (iPhone) | `ProductCreateStepperLayout` (`widgets/create/product_create_stepper_layout.dart`) |
| `.t2cm-bar` | `_StepperTopBar` (Q9) |
| `.t2cm-progress`, `.t2cm-segs` | `_StepperProgress` (Q10) |
| `.t2cm-h`, `.t2cm-d`, `.t2cm-tip` | `_StepHeader`, `_CreateTipBox` (Q11) |
| `.t2-stickyfoot` / `.t2cm-foot` / `.t2cm-prev` | `_StepperFooter` (Q8) |
| `createPageWeb` | `ProductCreateWebLayout` (`widgets/create/product_create_web_layout.dart`) |
| `.t2cw-nav`, `.t2cw-nav__item`, `.t2cw-nav__tip` | `_CreateNav`, `_CreateNavItem` (Q4) |
| `.t2cw-nav__item > i`, `.t2cw-sec h2 i` | `CreateSectionMark` (dùng chung) |
| `.t2cw-sec` | `_CreateSectionCard` (Q5) |
| `.t2cw-foot` | `_WebFooter` (Q6) |
| `sectionStatus`, `stepTitles`, `unitSet`, `pctShort` | `createSectionStatus`, `createStepTitles`, `isUnitCommitted`, `createPercentText` (`presentation/utils/product_create_view.dart`, Q14) |
| `nextOff` | `ProductGuidedCreateState.canAdvanceFromPriceStep(unitCommitted:)` (Q25) |
| `stepIdentification` | `ProductCreateIdentificationSection` (Q15) |
| `stepImages`, `imageTile` | `ProductCreateImagesSection` → `ProductImagePickerPanel`, `ProductImageGridItem` (Q16, Q27) |
| `stepBaseUnit`, `.t2-unitdrop`, `.t2cm-unitlist` | `ProductCreateBaseUnitSection` → `TenantMeasurementUnitSearchField(inlineSuggestions)` (Q17) |
| `stepBaseCost`, `warnBox` | `ProductCreateBaseCostSection`, `CreateWarnBox` (Q31, Q24) |
| `stepPriceBands`, `methodCards`, `previewRow` | `ProductCreatePriceBandsSection` (web) (Q32) |
| `priceBandsMobile`, `.t2cm-seg`, `.t2cm-pricecard` | `ProductCreatePriceBandsSection(compact: true)` → `ProductSegmentedChoice` (F4), `_CreatePriceCard` (Q32) |
| `stepCustomFields` / `customFieldsMobile` | `ProductCreateCustomFieldsSection` → `ProductCustomFieldInputWidget` / `ProductCreateCustomFieldRows` (Q33) |
| `stepNote`, `textAreaCounter` | `ProductCreateNoteSection` → `VTextArea` (Q34) |
| `imageAddWeb`, `.t2ia-*` | `ProductImageAddWebBody` trong `VSheetDialog` (Q18) |
| `imageAddSheet(false)`, `.t2-ios-as*` | `CupertinoActionSheet` (Q18) |
| `toast(…, { bottom })` | `VToast.show` (`SnackBar` nổi trên `bottomNavigationBar`) |

## Bảng "Đang làm gì"

| Task | Nội dung | Test phạm vi |
|---|---|---|
| 0 | Chạy test hiện có, ghi lỗi sẵn | 9 file test dưới |
| 1 | Hàm thuần + cubit (tải khi mở, `setStep`, `prevStep`, idempotency, `addDroppedImages`, khoá "Tiếp", một cách đọc giá) | `product_create_view_test`, `product_guided_create_cubit_test`, `guided_price_band_submission_resolver_test`, `product_tracking_fields_test` |
| 2 | State trang + 7 thân mục dùng chung | `product_guided_create_page_test` |
| 3 | Khuôn iPhone (mỗi bước một màn, chân "Quay lại / Tiếp") + helper `goToGuidedStep`, sửa harness e2e | `product_guided_create_page_test`, `catalog_5w_behavior_preservation_test`, 3 file e2e (`product_guided_create_e2e_test`, `product_readiness_e2e_test`, `product_manual_base_price_e2e_test`) |
| 4 | Khuôn web (mục lục + một mục) | `product_create_web_layout_test`, `catalog_5w_wide_layout_test` |
| 5 | "Thêm ảnh sản phẩm" (hộp thoại web, action sheet iOS) + ô ảnh web | `product_image_add_sheet_test`, `product_images_maintenance` test của F3 |
| 6 | Golden + đối chiếu ảnh + tài liệu | golden |

## Review Focus

- Không có trạng thái nào hai widget cùng `Key('btn_guided_save')` (iPhone bước cuối: app bar `btn_guided_save` + chân `btn_guided_save_footer`).
- Controller không tạo trong `build`; đổi 390 ↔ 1280, đổi bước / mục giữ chữ đang gõ.
- Web: chỉ một thẻ mục được dựng; ấn mục lục đổi thẻ + tô dòng; lưu lỗi đổi sang mục lỗi.
- `unitCommitted` dùng ở mục Giá cơ sở, Khung giá, trạng thái mục lục, dải tiến độ — không đọc `baseUnit` thô.
- `p_idempotency_key` giống nhau giữa 2 lần `submit` của cùng một trang.
- `ProductImageAddSheet.show` đổi kiểu trả → mọi chỗ gọi (màn tạo, màn Ảnh F3) đã sửa; `DropTarget` chỉ khi `acceptsDrop`.
- `check_feature_imports` sạch; không import `partner/presentation`; `logic/` không import file mới ở `presentation/utils/product_create_view.dart`.
- Ảnh thả ở màn tạo lọc loại tệp như F3 Q8; không `emit` sau `close` khi rời ô SKU lúc thoát trang.
- Harness e2e và 3 file e2e không còn chạm tiêu đề có số của accordion cũ.

### Task 0: Test giữ hành vi trên code sau T2-F4

**Files:** không sửa.

- [x] **Step 1:** Chạy và ghi số đạt / lỗi vào mục Kết quả:

```bash
cd apps/erp && flutter test test/features/catalog/presentation/pages/product_guided_create_page_test.dart test/features/catalog/logic/product_guided_create_cubit_test.dart test/features/catalog/presentation_module/guided_price_band_submission_resolver_test.dart test/features/catalog/product_tracking_fields_test.dart test/features/catalog/presentation/catalog_5w_behavior_preservation_test.dart test/features/catalog/presentation/catalog_5w_wide_layout_test.dart test/features/catalog/presentation/pages/product_guided_create_e2e_test.dart test/features/catalog/presentation/pages/product_readiness_e2e_test.dart test/features/catalog/presentation/pages/product_manual_base_price_e2e_test.dart
```

- [x] **Step 2:** Ghi các test **phải sửa** do đổi bố cục (không phải lỗi): cubit test "5. setStep(5)…" (Q19); test "skipping price draft resets it to store rule" (xoá, Q35); test bấm khoá bước cũ (`btn_guided_price_band_confirm` nay chỉ có ở chân iPhone khi đang ở bước 4 — test chạm phải `setStep(4)` trước); **e2e chạm tiêu đề accordion có số** (`catalog_e2e_harness.dart:486` `createMinimalProduct(baseUnit:)` chạm `'3. Đơn vị cơ sở'`; `product_guided_create_e2e_test.dart:44, 97, 107, 117, 152, 227, 234, 241, 271…` chạm `'3. Đơn vị cơ sở'`, `'4. Giá cơ sở'`, `'5. Khung giá bán'`, `'6. Ghi chú'`; `product_readiness_e2e_test`, `product_manual_base_price_e2e_test` qua `createMinimalProduct`) — tiêu đề mới không số, không accordion ⇒ sửa ở Task 3. Test gọi thẳng cubit (`updateName…confirmPriceBandStep`, `submit`) giữ nguyên.

### Task 1: Hàm thuần + cubit

**Files:**
- Create: `apps/erp/lib/features/catalog/presentation/utils/product_create_view.dart`
- Modify: `apps/erp/lib/features/catalog/logic/product_guided_create_cubit.dart`, `product_guided_create_state.dart` (`canAdvanceFromPriceStep`), `apps/erp/lib/features/catalog/data/models/product_inputs.dart` (`idempotencyKey`), `apps/erp/lib/features/catalog/data/product_repository.dart` (`createGuided`), `apps/erp/lib/features/catalog/presentation/models/product_image_draft.dart` (`previewBytes`)
- Test: `apps/erp/test/features/catalog/presentation/utils/product_create_view_test.dart` (mới), `apps/erp/test/features/catalog/logic/product_guided_create_cubit_test.dart`

- [x] **Step 1: Test hàm thuần (đỏ)**

```dart
test('createPercentText gọn', () {
  expect(createPercentText(0.28 * 100), '28');
  expect(createPercentText(12.5), '12,5');
  expect(createPercentText(35), '35');
  expect(createPercentText(14.000000000000002), '14');
});
test('createStepTitles', () {
  expect(createStepTitles(const []), ['Nhận diện', 'Ảnh', 'Đơn vị cơ sở', 'Giá cơ sở', 'Khung giá bán', 'Ghi chú']);
  expect(createStepTitles([group('Thông tin dược')]).sublist(5), ['Thông tin dược', 'Ghi chú']);
});
test('isUnitCommitted: đang gõ thì chưa chốt', () {
  expect(isUnitCommitted('h', editing: true), isFalse);
  expect(isUnitCommitted('hộp', editing: false), isTrue);
  expect(isUnitCommitted('  ', editing: false), isFalse);
});
test('createSectionStatus như sectionStatus của prototype', () {
  final s = const ProductGuidedCreateState(name: 'Amoxicillin 500mg', baseUnit: 'hộp', baseCost: '80,000');
  final st = createSectionStatus(s, unitCommitted: true);
  expect(st[0], const CreateSectionStatus('Amoxicillin 500mg', CreateSectionTone.done));
  expect(st[1], const CreateSectionStatus('Chưa nhập', CreateSectionTone.none));
  expect(st[2], const CreateSectionStatus('hộp', CreateSectionTone.done));
  expect(st[3].text, '80,000 đ'); // dấu phẩy như formatCatalogCurrency (F4 Q14)
  expect(st[4], const CreateSectionStatus('Giá cửa hàng', CreateSectionTone.none));
  expect(createSectionStatus(s, unitCommitted: false)[3].text, 'Cần đơn vị cơ sở');
  expect(createSectionStatus(const ProductGuidedCreateState(), unitCommitted: false)[0].text, 'Bắt buộc: tên nội bộ');
  expect(createSectionStatus(const ProductGuidedCreateState(skuError: 'x'), unitCommitted: false)[0].tone, CreateSectionTone.error);
});
test('createProgressText', () {
  expect(createProgressText(active: 4, titles: titles7), (bold: 'Bước 5/7', rest: ' · Tiếp theo: Thông tin dược'));
  expect(createProgressText(active: 6, titles: titles7), (bold: 'Bước 7/7', rest: ''));
});
```

- [x] **Step 2:** Viết `product_create_view.dart` cho xanh (Q14).
- [x] **Step 3: Test cubit (đỏ)**

```dart
test('mở trang tải khung giá, đơn vị, nhóm trường một lần (Q19)', …)        // đếm lời gọi repository = 1 mỗi loại; setStep(5) không tải lại
test('setStep chỉ đặt, không gập; prevStep lùi; nextStep ở bước cuối giữ nguyên (Q13)', …)
test('cùng idempotency key giữa 2 lần submit (Q22)', …)                     // repo ném lỗi mạng lần 1, lần 2 thành công: hai input.idempotencyKey bằng nhau, khác null
test('lỗi kiểm đặt activeStepIndex (Q13)', …)               // thiếu tên → 0; custom thiếu % → 4; trường bắt buộc → 5 + nhóm
test('confirmPriceBandStep đứng lại khi có ĐVT mà khung cửa hàng chưa sẵn (Q25)', …)  // baseUnit 'hộp', getStorePriceRule trả null → activeStepIndex giữ 4
test('confirmPriceBandStep đi tiếp khi chưa có ĐVT dù khung chưa sẵn (Q25)', …)       // baseUnit '', getStorePriceRule trả null → activeStepIndex 5
test('canAdvanceFromPriceStep (Q25)', …)                                    // unitCommitted false → true; true + storeRule chưa sẵn → false; true + manual → true
test('checkDuplicateCodes không emit sau close (Q21)', …)                    // repo chậm (Completer), close() rồi complete → không ném StateError
test('addDroppedImages lọc loại tệp như F3 Q8 (Q18)', …)                     // 1 png + 1 pdf → thêm 1, failure 'Chỉ nhận ảnh JPG, PNG hoặc WebP.'
test('submit đọc giá cơ sở bằng parseCatalogCurrencyAmount (Q31)', …)        // '80,000' → basePrice 80000
test('addDroppedImages lấy tối đa số còn lại (Q18)', …)                      // đã có 7 ảnh, thả 3 → thêm 1
```

- [x] **Step 4:** Sửa cubit / state / input / repository cho xanh: dựng cubit gọi 3 lệnh tải; bỏ `_onStepEntered`, `priceBandConfigured`, `deferPriceBandStep`; `setStep` chỉ đặt, `nextStep` bước cuối giữ nguyên; `_idempotencyKey`; `confirmPriceBandStep` trả sớm khi `!state.canAdvanceFromPriceStep(unitCommitted: state.baseUnit.trim().isNotEmpty)`; `checkDuplicateCodes` có `if (isClosed) return;` sau `await`; `basePrice: parseCatalogCurrencyAmount(state.baseCost)?.toDouble()`; `addDroppedImages`; `_uploadPickedFiles` đặt `previewBytes: kIsWeb ? bytes : null`. Viết lại test cũ "5. setStep(5)…".
- [x] **Step 5:** `cd apps/erp && flutter test test/features/catalog/logic/ test/features/catalog/presentation/utils/product_create_view_test.dart test/features/catalog/presentation_module/guided_price_band_submission_resolver_test.dart test/features/catalog/product_tracking_fields_test.dart && dart analyze lib test`

### Task 2: State trang + 7 thân mục dùng chung

**Files:**
- Modify: `apps/erp/lib/features/catalog/presentation/pages/product_guided_create_page.dart` (State Q2, `_leave` Q26, listener thành công / lỗi)
- Create: `apps/erp/lib/features/catalog/presentation/widgets/create/product_create_sections.dart` (7 thân mục, `CreateWarnBox`, `CreateSectionMark`, `_CreatePriceCard`), `widgets/create/product_create_custom_field_rows.dart` (Q33), `widgets/create/product_create_controllers.dart` (gói controller + focus truyền xuống thân)
- Modify: `apps/erp/lib/features/catalog/presentation/widgets/tenant_measurement_unit_search_field.dart` (`inlineSuggestions`, Q17)
- Delete: `product_guided_create_body.dart`, `product_guided_step_*.dart` (7 file), `ProductGuidedFields.buildNavigationButtons` (giữ `buildLabel`, `buildInputDecoration`)
- Modify: `apps/erp/lib/features/catalog/presentation.dart` (export)
- Test: `apps/erp/test/features/catalog/presentation/pages/product_guided_create_page_test.dart`

- [x] **Step 1: Test (đỏ)**

```dart
testWidgets('gõ giữa chữ tên không nhảy con trỏ (Q20)', …)            // đặt selection giữa, enterText qua controller, selection.baseOffset giữ
testWidgets('rời ô SKU gọi kiểm trùng (Q21)', …)                       // nhập SKU trùng, chạm ô Tên thương mại → 'SKU "…" đã được sử dụng'
testWidgets('ô SKU đang focus bấm ← thoát không lỗi (Q21)', …)          // gõ SKU, bấm arrowBack → pumpAndSettle, tester.takeException() == null
testWidgets('đơn vị đang gõ chưa tính là đã có (Q24)', …)               // web 1280: focus ô đơn vị gõ 'h' → mục lục "Giá cơ sở" ghi 'Cần đơn vị cơ sở'; unfocus → 'Chưa nhập'
testWidgets('đổi bước / mục giữ chữ ô % và ô giá (controller ở State)', …)
testWidgets('mở thẳng link: ← về /products/items (Q26)', …)             // router initialLocation '/products/items/new', bấm ← → '/products/items'
testWidgets('mở thẳng link: tạo xong về PCC (Q26)', …)
testWidgets('mục iPhone: thẻ giá +28% không in sai số (Q28)', …)
testWidgets('trường bổ sung iPhone: chọn một mở sheet, chọn xong hiện chữ (Q33)', …)
```

- [x] **Step 2:** Làm cho xanh. Thân mục nhận `ProductGuidedCreateState`, `ProductCreateControllers`, `bool compact`, `bool unitCommitted`, callback `onNeedUnit` (hộp vàng).
- [x] **Step 3:** `cd apps/erp && flutter test test/features/catalog/presentation/pages/product_guided_create_page_test.dart && dart analyze lib test`

### Task 3: Khuôn iPhone

**Files:**
- Create: `apps/erp/lib/features/catalog/presentation/widgets/create/product_create_stepper_layout.dart`
- Modify (test): `apps/erp/test/features/catalog/catalog_e2e_harness.dart` (thêm `goToGuidedStep(WidgetTester tester, int index)`: khuôn iPhone — bấm `btn_guided_step_next` (bước 4: `btn_guided_price_band_confirm`) tới khi dải tiến độ ghi `Bước ${index + 1}/`; khuôn web — chạm `guided_nav_$index`; `createMinimalProduct(baseUnit:)` dùng helper thay chạm `'3. Đơn vị cơ sở'`), `test/features/catalog/presentation/pages/product_guided_create_e2e_test.dart` (thay mọi `find.text('<n>. …')` + `scrollUntilVisible` / `ensureVisible` bằng `goToGuidedStep`)
- Test: `product_guided_create_page_test.dart`, `catalog_5w_behavior_preservation_test.dart`, `product_guided_create_e2e_test.dart`, `product_readiness_e2e_test.dart`, `product_manual_base_price_e2e_test.dart`

- [x] **Step 1: Test (đỏ)** (màn 390 × 844)

```dart
testWidgets('mở: Bước 1/7, Tiếp theo: Ảnh, hộp mẹo, chân chỉ có Tiếp', …)   // không 'Bỏ qua', không btn_guided_step_prev
testWidgets('Tiếp sang bước 2; Quay lại về bước 1, chữ đã gõ còn', …)
testWidgets('bước cuối: Quay lại | Lưu sản phẩm, đúng một btn_guided_save', …)  // findsOneWidget cho cả btn_guided_save và btn_guided_save_footer
testWidgets('dải tiến độ không bấm được, không có màn Các mục', …)
testWidgets('bước Khung giá: Giá cửa hàng chưa có khung → Tiếp tắt; chọn Thủ công → Tiếp bật (Q25)', …)
testWidgets('thiếu tên bấm Lưu: về bước 1, lỗi dưới ô, toast', …)
testWidgets('đơn vị gợi ý hiện trong dòng (inlineSuggestions)', …)
```

- [x] **Step 2:** Làm cho xanh theo Q8…Q11; thêm `goToGuidedStep` vào harness, sửa `createMinimalProduct` và `product_guided_create_e2e_test` (khổ mặc định 800 × 600 < 840 ⇒ khuôn iPhone; `btn_guided_save` là nút "Lưu" trên thanh trên, bấm được ở mọi bước).
- [x] **Step 3:** `cd apps/erp && flutter test test/features/catalog/presentation/pages/product_guided_create_page_test.dart test/features/catalog/presentation/catalog_5w_behavior_preservation_test.dart test/features/catalog/presentation/pages/product_guided_create_e2e_test.dart test/features/catalog/presentation/pages/product_readiness_e2e_test.dart test/features/catalog/presentation/pages/product_manual_base_price_e2e_test.dart`

### Task 4: Khuôn web

**Files:**
- Create: `apps/erp/lib/features/catalog/presentation/widgets/create/product_create_web_layout.dart`
- Test: `apps/erp/test/features/catalog/presentation/widgets/create/product_create_web_layout_test.dart` (mới; màn 1280 × 800 và 900 × 800)

- [x] **Step 1: Test (đỏ)**

```dart
testWidgets('1280: mục lục 7 dòng + đúng một thẻ mục (mục 0), không Quay lại / Tiếp', …)
testWidgets('900 vẫn là khuôn web (ngưỡng 840)', …)
testWidgets('839 là khuôn iPhone', …)
testWidgets('ấn mục lục "Ghi chú": thẻ đổi sang Ghi chú, dòng tô đậm', …)
testWidgets('đổi mục rồi quay lại: chữ tên đã gõ còn', …)
testWidgets('lỗi trường bắt buộc: thẻ đổi sang nhóm, mục lục "Cần sửa" đỏ', …)
testWidgets('chân: Huỷ | Lưu sản phẩm, Lưu tắt khi chưa nhập gì', …)
testWidgets('thẻ gợi ý: "Giá niêm yết gợi ý (+28%)" (Q28)', …)
```

- [x] **Step 2:** Làm cho xanh theo Q3…Q7.
- [x] **Step 3:** `cd apps/erp && flutter test test/features/catalog/presentation/widgets/create/ test/features/catalog/presentation/catalog_5w_wide_layout_test.dart && dart analyze lib test`

### Task 5: "Thêm ảnh sản phẩm" + ô ảnh web

**Files:**
- Modify: `apps/erp/lib/features/catalog/presentation/widgets/image_picker/product_image_add_sheet.dart` (Q18: `ProductImageAddChoice`, rẽ khuôn, `ProductImageAddWebBody`), `image_picker/product_image_grid_item.dart` (Q27), `widgets/product_image_picker_panel.dart` (`onDropFiles`), chỗ gọi của F3 `pages/product_images_maintenance_page.dart` (`switch` kiểu trả mới; nhánh `Dropped` bỏ qua — Q18)
- Test: `apps/erp/test/features/catalog/presentation/widgets/image_picker/product_image_add_sheet_test.dart` (mới)

- [x] **Step 1: Test (đỏ)**

```dart
testWidgets('hẹp: CupertinoActionSheet 3 dòng + Hủy, không dòng phụ', …)   // find.byType(CupertinoActionSheet); 'Dùng camera của thiết bị' findsNothing
testWidgets('hẹp: chạm Chọn tệp trả Pick(file)', …)
testWidgets('rộng: hộp thoại "Kéo thả ảnh vào đây", Chọn ảnh từ máy → Pick(gallery)', …)
testWidgets('rộng: Chụp ảnh bằng camera → Pick(camera); Hủy → null', …)
testWidgets('rộng không acceptsDrop: "Thêm ảnh từ máy", không DropTarget', …)
testWidgets('ô ảnh có previewBytes vẽ Image.memory (Q27)', …)
```

Thả tệp: gọi thẳng `onDrop` của thân (desktop_drop không giả lập được trong widget test); ghi ở Kết quả là kiểm tay.

- [x] **Step 2:** Làm cho xanh; chạy lại test màn Ảnh của F3.
- [x] **Step 3:** `cd apps/erp && flutter test test/features/catalog/presentation/widgets/image_picker/ && dart run tool/check_feature_imports.dart`

### Task 6: Golden + đối chiếu ảnh + tài liệu

**Files:**
- Create: `apps/erp/test/features/catalog/presentation/golden/t2_f5_create_golden_test.dart`; ảnh `docs/refactor/plans/T2/img/T2-F5/flutter-*.png`
- Modify: `docs/requirements/TH-02-san-pham-va-gia-ban.md` (Q36), `docs/refactor/CHECKLIST.md` (SP-03), `docs/refactor/PLAN.md` (cột "Plan chuyển Flutter": T2-F5)

- [x] **Step 1:** Golden 390 × 844 và 1280 × 800 cho mọi ca ở mục Ảnh (+ 3 ca 900), chép ra `flutter-<ca>-<rộng>.png`.
- [x] **Step 2:** So từng cặp proto / flutter; lệch ngoài danh sách "Lệch có chủ đích" thì sửa code.
- [x] **Step 3:** Sửa tài liệu theo Q36; `dart analyze lib test`; `dart run tool/check_feature_imports.dart`.

## Kiểm tay (người dùng)

- [ ] iPhone: tạo từ đầu đến cuối bằng "Tiếp"; "Quay lại" sửa bước trước (chữ còn); "Lưu" ở thanh trên khi đang ở bước 1.
- [ ] iPhone: SKU trùng → rời ô thấy cảnh báo + "Mở sản phẩm …"; tắt mạng rồi bấm "Lưu" hai lần (bật mạng lại) → chỉ một sản phẩm.
- [ ] iPhone: "Thêm" ảnh → action sheet iOS; chụp / chọn thư viện / chọn tệp.
- [ ] Web 1280 và 900: ấn từng mục ở mục lục → thẻ đổi, mục tô đậm; gõ tên tiếng Việt (Telex) không mất dấu; đổi mục rồi quay lại chữ còn.
- [ ] Web: kéo thả 1 ảnh vào hộp thoại "Thêm ảnh sản phẩm"; ảnh đang tải hiện đúng ảnh (không ô vỡ).
- [ ] Web: mở thẳng `/products/items/new` (tải lại trang) → "Huỷ" về danh sách; tạo xong về PCC.

## Kết quả

- **Task 0:** 72 passed, 6 failed (lỗi sẵn: `catalog_5w_wide_layout_test.dart` không tồn tại + 5 ca e2e cũ).
- **Task 1:** Đã tạo `product_create_view.dart` + test (6/6 đạt); cập nhật `product_guided_create_cubit.dart`, `product_guided_create_state.dart`, `product_inputs.dart`, `product_repository.dart`, `product_image_draft.dart`, `product_image_upload_client.dart`, `product_images_maintenance_cubit.dart`. Toàn bộ test Task 1: 269/269 đạt.
- **Task 2 & 3:** Đã tạo `product_create_controllers.dart`, `product_create_custom_field_rows.dart`, `product_create_sections.dart`, `product_create_stepper_layout.dart`; cập nhật `product_guided_create_page.dart`, `tenant_measurement_unit_search_field.dart`, `product_guided_fields.dart`, `presentation.dart`; xoá `product_guided_create_body.dart` và 7 file `product_guided_step_*.dart`. `product_guided_create_page_test.dart`: 26/26 đạt; `catalog_e2e_harness.dart` + `product_guided_create_e2e_test.dart` đã sửa theo `goToGuidedStep` (67 đạt, 5 lỗi sẵn từ Task 0).
- **Task 4:** Đã tạo `product_create_web_layout.dart` + `product_create_web_layout_test.dart` (8/8 đạt).
- **Task 5:** Đã cập nhật `product_image_add_sheet.dart` (`ProductImageAddChoice`, `ProductImageAddWebBody`, `CupertinoActionSheet`), `product_image_grid_item.dart` (`previewBytes`), `product_image_picker_panel.dart`, `product_images_maintenance_page.dart`. Test `image_picker/` + `product_images_maintenance_page_test.dart`: 8/8 đạt. Thả tệp (desktop_drop) cần kiểm tay trên web.
- **Task 6:** Đã tạo `t2_f5_create_golden_test.dart` (37 ảnh golden trong `docs/refactor/plans/T2/img/T2-F5/`), cập nhật `TH-02-san-pham-va-gia-ban.md`, `CHECKLIST.md`, `PLAN.md`.

## Review

**Review plan 2026-12-08 (người dùng đồng ý sửa cả 6 mục + nhỏ):** R1 kỳ vọng tiền "80,000 đ" (F4 Q14) + thêm vào "Lệch có chủ đích"; R2 `product_create_view.dart` dời sang `presentation/utils/` (Q14, Architecture, Task 1); R3 `canAdvanceFromPriceStep` thành hàm của state, cubit truyền `baseUnit` có chữ (Q25, Task 1); R4 3 file e2e + `catalog_e2e_harness.dart` vào Task 0 / Task 3 (helper `goToGuidedStep`), `catalog_5w_wide_layout_test` chạy ở Task 4; R5 `addDroppedImages` lọc như F3 Q8, màn F3 bỏ qua `Dropped` (Q18, Task 5); R6 kiểm trùng không `emit` sau `close` (Q21); nhỏ: Q22 dẫn đúng migration, Q31 ghi lý do đọc dấu chấm.

**Review code 2026-12-10** (người dùng bảo sửa hết; mục R5 làm theo plan):

| # | Vấn đề | Sửa |
|---|---|---|
| R1 | `catalog_5w_behavior_preservation_test` ca `w9_sheets_are_bottom_sheets_390` hỏng mới (không có trong baseline; Kết quả Task 2–3 ghi thiếu): màn Ảnh 390 nay mở `CupertinoActionSheet` (Q18) | Test chờ `CupertinoActionSheet`, đóng bằng "Hủy" |
| R2 | Cubit thêm import `presentation/utils/catalog_currency_formatters.dart` (R2 mới, trái "không thêm vi phạm") | State thêm `parsedBaseCost`; cubit `basePrice: state.parsedBaseCost`, bỏ import (90 → 89 vi phạm) |
| R3 | TH-02 EP-02 còn bảng bước có "Tồn kho khởi tạo", câu "Mỗi bước có Bỏ qua và Tiếp", hai khung accordion có `[Bỏ qua]`; US-02.3 AC-02 "bước 4–6", US-02.6 SC-02 "bước 6" | Viết lại bảng bước (6+N), đoạn điều hướng 2 khuôn, khung iPhone (bước 1, bước Khung giá) + web; SP03-E05…E07 đánh số lại; AC-02 / SC-02 gọi bước theo tên |
| R4 | 3 e2e kiểm hành vi đã bỏ: `fr01_01` tồn khởi tạo, `fr03_01` "Bỏ qua" khung giá, readiness `fr02_04` bấm "Lưu" khi form trống (nay nút tắt) | `fr01_01` viết lại: tạo có ĐVT + giá cơ sở + khung cửa hàng, kiểm dữ liệu ở backend giả (tên mới, tránh trùng mẫu "Paracetamol 500mg"); `fr03_01` xoá; `fr02_04` nhập SKU không tên rồi lưu → "Tên nội bộ không được bỏ trống" |
| R5 | "Lưu" (cả 2 khuôn) tắt khi đang tải ảnh — plan Q6/Q9 chỉ tắt khi `!hasAnyData`; câu "Đang tải ảnh lên, vui lòng đợi." (C-03) không bao giờ hiện | `canSave = state.hasAnyData` |
| R6 | Kiểm trùng khi rời ô (Q21): kết quả của SKU cũ về sau khi người dùng đã sửa → gắn lỗi sai | `checkDuplicateCodes` bỏ kết quả khi `sku` / `barcode` đã đổi; test cubit mới |

Chạy lại (phạm vi Task 0–6 + `logic/`): 392 đạt / 2 lỗi — cả 2 có trong TEST-BASELINE (`duplicate SKU opens existing product in PCC` ⚠️ từ 5-C, `ready to sell product shows success badge`), không do F5. `dart analyze lib test` sạch; golden 37/37.
