# T2-F4 Đơn vị (SP-09) + Giá cơ sở (SP-11) + Khung giá (SP-12) + Sửa khung giá (SP-13) — Implementation Plan

> Phase: 10-8 (Theme 2 về Flutter) · Trạng thái: Plan ✅ (duyệt 2026-12-08, kể cả các mục "mặc định Claude chọn"; bổ sung review 2026-12-08 đã duyệt — Q1, Q14, Q17, Q18, Q22, Q24 sửa; người dùng chốt A giữ RPC khung giá, B lưu khung cửa hàng chờ, C giữ dấu phẩy tiền; Task 0, 1, 2, 4, 5 sửa test) | Làm ✅ (2026-12-09) | Review ⬜
> **Điều kiện bắt đầu: T2-F3 Làm ✅** (dùng của F2: `rootNavigatorKey`, `ProductSubroutePage`, `ProductSubrouteScope`, `ProductRouteDialog`, `ProductPccLocation`, `ProductPccActions`, `ProductSubrouteReturnListener`, `ProductSubrouteScope.maybeOf`; của F3: `ProductFormDialog`, `ProductFormDialogFooter`, `ProductRouteDialog.footer` (× / nền mờ gọi `maybePop`), `productPccBase`, `CatalogUiMapper.listItemFromControlCenter`, `ProductListItemModel.version`). Số dòng trong plan là code **trước F2** (lúc viết); chỗ F2 / F3 dời thì gọi theo tên.
> Tài liệu: PLAN.md mục 10-8 dòng "Theme 2 (TH-02)"; TH-02 EP-04 (US-04.1…04.4), EP-06 (US-06.1…06.3), mục 5.7, 5.9…5.11, 6.4; KI-14, KI-16, KI-22; CHECKLIST SP-09, SP-11…13.

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking. **Không có bước commit** (AGENTS.md): xong mỗi task liệt kê file đã sửa ở mục Kết quả.

**Goal:** Bốn màn SP-09, SP-11, SP-12, SP-13 có **hai bố cục mới** đúng prototype đã chốt — web: hộp thoại giữ route trên khu Sản phẩm (600 / 600 / 760 / 680); iPhone: bố cục chốt 2026-12-03 (khác F3, ở đây iPhone **cũng vẽ lại**). Đơn vị quy đổi mở thao tác bằng nút ⋮ (bỏ nhấn giữ); "Cách tính" là nút phân đoạn. Sửa kèm: nút "Lưu thay đổi" của màn đơn vị làm mất chữ đang gõ, tải đơn vị lỗi bị nuốt, khung giá lỗi tải không thử lại được, khung chờ giá cơ sở ghi "Thiết lập", sàn > niêm yết không nói lý do, không áp được khung cửa hàng không nói lý do, tỷ lệ 0 % / thập phân hiện sai.

**Architecture:** 4 route top-level thành route con của `/products/items/:productId` (và `/view`) ở navigator gốc, dựng bằng `ProductSubroutePage`; SP-13 là route con của SP-12 (`price-bands/edit`). Mỗi trang giữ cubit + controller trong State **trên** chỗ rẽ khuôn (`ProductSubrouteScope.maybeOf(context)?.isDialog ?? false`): web → `ProductFormDialog` + thân `*WebBody`, iPhone → `VPageScaffold` + thân `*NarrowBody`. Hàm thuần (chênh lệch giá, % so với giá cơ sở, định dạng tỷ lệ, lý do không áp được khung cửa hàng, thứ tự / trạng thái dòng khung giá) vào `logic/product_price_view.dart` và `logic/product_units_view.dart`. Menu ⋮ và nút phân đoạn là widget riêng của catalog (không import `partner/presentation`).

**Tech Stack:** Flutter 3.44.8, flutter_bloc, go_router 17.5.0, `c45_design_system` 1.10.0 (`VMoneyField`, `VMoneyInputFormatter`, `VSheetDialog`, `showVBottomSheet`).

**Spec:** thiết kế "Theme 2 về Flutter" duyệt trong chat 2026-12-07 (chép ở T2-F1 mục "Thiết kế đã duyệt": màn con web là hộp thoại giữ route; F4 = SP-09, 11…13). Nguồn hình: web `app/pcc-web.js` (`unitsBody`, `basePriceBody`, `priceBandsBody`, `editBandBody`), iPhone `app/sub.js` (`unitsMobile`, `basePriceRows`, nhánh `group` của `priceBandsPage`, `editBandMobile`), chung `editBandParts`, `UNIT_SHEETS`, `overwriteSheet`; ghép ở `app/main.js`; CSS `styles/t2.css` (thư mục `specs/themes/theme-02/03.design/prototype/html/`).

## Global Constraints

- Như T2-F1…F3. Giữ `Key` (cả hai khuôn): `wgt_e06_u01_fr01_01` (SP-11), `input_base_price_amount`, `btn_manual_base_price_save`, `input_base_unit_name`, `input_conversion_unit_name`, `input_conversion_unit_rate`, `dropdown_conversion_unit_matches`, `dropdown_tenant_measurement_unit_matches`, `dropdown_tenant_measurement_unit_item_<id>`, `btn_add_conversion_unit`, `btn_submit_conversion_unit`, `conversion_unit_item_<id>`, `btn_expand_conversion_unit_<id>` (**nay là nút ⋮**, Q9), `btn_toggle_conversion_unit_<id>`, `btn_delete_conversion_unit_<id>`, `btn_confirm_deactivate_conversion_unit`, `btn_confirm_reactivate_conversion_unit`, `btn_confirm_delete_conversion_unit`, `btn_suggest_deactivate_conversion_unit`, `btn_price_band_save`, `dlg_price_band_overwrite`, `btn_price_band_overwrite_cancel`, `btn_price_band_overwrite_confirm`, `wgt_e06_u02_fr02_01`, `wgt_e06_u02_fr03_01`.
- Chữ (toast, câu kiểm tra, câu sheet) giữ nguyên trừ điều ghi ở Quyết định. Không đổi RPC, không migration (đã kiểm: `set_manual_base_price`, `set_product_unit_price_band`, `apply_store_price_rule`, `set_product_base_unit`, `add_product_conversion_unit` **không** có tham số version — không gửi version ở plan này).
- Không sửa `c45_design_system`. Widget mới trong `features/catalog/presentation/`; không import `presentation/` của feature khác.
- Chỉ chạy test liệt kê ở từng task; **không** `flutter test` toàn app. `cd apps/erp && dart run tool/check_feature_imports.dart` không thêm vi phạm.

## Quyết định

| # | Quyết định | Lý do |
|---|---|---|
| Q1 | **Route**: xoá 4 route top-level `/products/items/:productId/measurement-units`, `/manual-base-price`, `/price-bands`, `/price-bands/edit` (`app_router.dart:384-441`, khai báo **trước** ShellRoute nên khớp trước). Thêm vào `routes:` của `GoRoute(':productId')` trong khu Sản phẩm **và** của `/products/items/:productId/view` (như F2 Q4, F3 Q1): `measurement-units` (`maxWidth: 600`), `manual-base-price` (600), `price-bands` (760, `routes: [GoRoute(path: 'edit', …680)]`) — tất cả `parentNavigatorKey: rootNavigatorKey`, `name` giữ (bản `/view` thêm hậu tố `.view`), `redirect` giữ kiểu `extra` như cũ nhưng trả `productPccBase(state.matchedLocation)` (thiếu `extra` ở `/view/manual-base-price` → về `/products/items/:id/view`, không về khung thường). **Riêng `price-bands` không đòi `extra`**: go_router 17.5.0 chạy redirect của **mọi** route trong chuỗi khớp với cùng `extra` (`configuration.dart:437-538` `_getRouteLevelRedirect`) ⇒ khi SP-12 đẩy `…/price-bands/edit` với `EditProductUnitPriceBandRouteArgs`, redirect / ép kiểu `extra` của cha sẽ đẩy về PCC hoặc ném lỗi; app cũng không có `extraCodec` ⇒ Back / Forward trình duyệt trả `extra == null`. `price-bands` dựng từ `pathParameters['productId']`, `productName` lấy từ `ProductPriceBandsRouteArgs` **hoặc** `EditProductUnitPriceBandRouteArgs` nếu có, không thì `''` (không phụ đề); không redirect. **Review 2026-12-08:** Back trình duyệt từ `…/edit` về `…/price-bands` dựng lại trang với `extra == null` (cùng `pageKey` nên State còn) ⇒ State SP-12 giữ tên khác rỗng đầu tiên (`_productName = widget.productName.isNotEmpty ? widget.productName : _productName` ở `didUpdateWidget`) để phụ đề SP-12 và tên truyền sang SP-13 không mất. `price-bands/edit` thiếu `extra` → `'${productPccBase(loc)}/price-bands'` (về SP-12, không về PCC) | Thiết kế đã duyệt; F2 Q4, F3 Q1 |
| Q2 | **Đường dẫn khi đẩy**: `ProductPccActions.openUnits/openBasePrice/openPriceBands` đẩy `'${ProductPccLocation.of(context).base}/<x>'`; checklist (CTA `missing_base_unit`, `missing_price`, `missing_price_band`) đẩy `'${productPccBase(GoRouterState.of(context).matchedLocation)}/<x>'` (như F3 Q2 với ảnh); SP-12 đẩy `'${productPccBase(GoRouterState.of(context).matchedLocation)}/price-bands/edit'` | PCC / checklist mở từ `/view` phải đẩy về `/view/...` |
| Q3 | **Snapshot từ PCC**: `openUnits` → `ProductMeasurementUnitsRouteArgs(product: CatalogUiMapper.listItemFromControlCenter(cc, base: product))` (mapper đã chép `baseUnit: cc.units.baseUnitName`); `openBasePrice` → `ProductManualBasePriceRouteArgs(product: <snapshot>, basePriceCard: cc.basePrice)`; `openPriceBands` giữ `ProductPriceBandsRouteArgs(productId, productName: cc.profile.name)`. Checklist giữ cách dựng hiện có (thẻ giá rỗng ở CTA `missing_price`) | Một nguồn như F3 Q16 |
| Q4 | **SP-13 chồng lên SP-12 trên web**: `ProductSubroutePage` (F2) thêm `bool hideWhenCovered = false`; nhánh rộng của `buildPage` bọc `Builder` đọc `ModalRoute.of(context)!.isCurrent` → `Visibility(visible: isCurrent \|\| !hideWhenCovered, maintainState: true, maintainAnimation: true, child: Stack[nền mờ, hộp])`. Route `price-bands` đặt `hideWhenCovered: true` ⇒ khi SP-13 mở, hộp SP-12 **và nền mờ của nó** ẩn, chỉ còn một nền mờ + hộp SP-13 trên khu (đúng ảnh `proto-edit-band__*-1280`). SP-12 không mở hộp thoại / sheet nào của riêng nó nên không bị ẩn nhầm — **mặc định Claude chọn** (prototype là ảnh tĩnh, không vẽ SP-12 ở sau) | Hai `ProductSubroutePage` chồng nhau sẽ có 2 nền mờ + hộp SP-12 lộ sau SP-13 |
| Q5 | **SP-12 tải lại khi trở lại trên cùng** (thay `await context.push<bool>` + `didChange`): State trang SP-12 trong `didChangeDependencies` đọc `ModalRoute.of(context)?.isCurrent`; đổi `false → true` ⇒ `cubit.loadPriceBands()`. Bắt cả Back trình duyệt từ `/price-bands/edit` (F2 Q5: future của `push` không hoàn tất tin cậy khi Back trình duyệt). SP-13 vẫn `context.pop(true)` khi lưu xong. PCC tự tải lại khi URL về `base` (F2 `ProductSubrouteReturnListener`, không đổi) | F2 Q5 |
| Q6 | **Khung hộp thoại** (← `formDialog`, `cls`): bề ngang do route đặt (Q1: 600 / 600 / 760 / 680 qua `ProductSubroutePage(maxWidth)`; `ProductFormDialog` không nhận `maxWidth` — F3 Q3, review F3 2026-12-08). SP-09 `ProductFormDialog(title: 'Đơn vị đo lường', subtitle: tên, footer: Q10)`; SP-11 `('Giá cơ sở', tên, footer: "Huỷ \| Lưu thay đổi" bật khi có ĐVT và đã đổi, đang lưu → vòng)`; SP-12 `('Khung giá bán', tên)` **không chân** (`noFoot` → đệm đáy 16 dưới thân); SP-13 `('Khung giá bán', '<tên> · <tên đơn vị>', footer: saveKey `btn_price_band_save`)`. Thân SP-09 / SP-11 / SP-13 là **một nhóm** (không `Divider` giữa nhóm) | `main.js:197-241`; ảnh `proto-*-1280` |
| Q7 | **SP-09 web** (← `unitsBody`, `.t2un*`): cột khe 20. Mục "ĐƠN VỊ CƠ SỞ": `Wrap(crossAxisAlignment: center)` [nhãn `caption` 12/18 w700 `textSecondary` + khe 12 + chip tên (`.t2un-chip`: đệm 4/14, viền `borderBrand`, bo tròn, nền `surfaceBrand`, `bodyDefault` 14/22 w700 `textBrand`)], khe 8, "Đơn vị cơ sở không đổi được sau khi đã đặt." `bodySmall` 13/20 w500 `textSecondary`. Chưa có: nhãn, khe 8, "Chưa thiết lập (không bắt buộc)." `bodyDefault` w500 `textPrimary`, khe 12, `_AddLineButton` "Thiết lập đơn vị cơ sở". Đang nhập: biểu mẫu Q8c. Mục "ĐƠN VỊ QUY ĐỔI (n)" (nhãn lề dưới 8): chưa có ĐVT → câu "Cần đặt…"; danh sách `.t2un-list` (viền `borderDefault` bo 12, gạch giữa dòng): dòng cao tối thiểu 56, đệm trái 12 phải 8, khe 12 — ô icon 32 bo 8 nền `background` icon `inventory` 18 `textSecondary` · [tên `bodyDefault` w600 + (tắt) nhãn "Đã tắt" (đệm 1/8, bo tròn, nền `VColors.neutral150`, 12/18 w600 `textSecondary`)] giãn · "20 x hộp" `bodyDefault` w600 số đều · nút ⋮ 36 bo `VRadius.button` (hover / đang mở nền `neutral150`); đơn vị tắt: tên + tỉ lệ `textSecondary`. Rỗng (không đang thêm) "Chưa có đơn vị quy đổi."; khe 12; `_AddLineButton` "Thêm đơn vị quy đổi" (`btn_add_conversion_unit`) hoặc biểu mẫu thêm Q8c | `pcc-web.js:176-203`, `t2.css:890-916`; ảnh `proto-units__*-1280` |
| Q8 | **SP-09 iPhone** (← `unitsMobile`, `.t2um*`), thân đệm 16, mục cách 20, tiêu đề mục **chữ thường** "Đơn vị cơ sở" / "Đơn vị quy đổi (n)" `bodySmall` w700 `textSecondary` lề 0/4/8. (a) Có ĐVT: khối đệm 14/16 viền `borderBrand` bo 12 nền `surfaceBrand` — tên `headingH3` 18 w700 `textBrand`, khe 4, câu không đổi được `caption` 12 `textSecondary`. Chưa có / đang nhập: thẻ (đệm 16, viền, bo 12, nền `surface`). (b) Danh sách khối bo 12 viền nền `surface`; dòng cao tối thiểu 52, đệm 4/4/4/16, khe 10: tên 15 w600 (+ `VBadge('Đã tắt', neutral, isSmall)`) giãn · "= 20 hộp" `bodyDefault` `textSecondary` số đều · nút ⋮ 44 tròn (đang mở nền `neutral150`); tắt → tên + tỉ lệ mờ 0.55. Rỗng: dòng "Chưa có đơn vị quy đổi." `textSecondary`; dòng cuối "+ Thêm đơn vị quy đổi" (đệm trái 14, khe 8, icon `add` 20, `bodyDefault` w600 `textBrand`, cả dòng bấm, `btn_add_conversion_unit`) hoặc dòng biểu mẫu (đệm 16). (c) Biểu mẫu (chung 2 khuôn, ← `baseEditForm` / `convAddForm`): nhãn `bodySmall` `textSecondary` (không `VFieldLabel`), khe 8, ô (`TenantMeasurementUnitSearchField` như hiện tại), khe 8, "Sẽ lưu ở dạng chữ thường: …", khe 16, hàng phải khe 8 ["Huỷ" chữ `textSecondary` cao 40 bo 20 (`.t2-skipbtn`), `VButton` "Lưu" / "Thêm"]; thêm quy đổi: hai cột khe 16 canh trên "Tên đơn vị" \| "Tỉ lệ (x hộp)" | `sub.js` `unitsMobile`, `t2.css:1313-1335`; ảnh `proto-units__*-390` |
| Q9 | **Menu ⋮ thay nhấn giữ** (cả 2 khuôn; README điểm 76): `ProductUnitRowMenu({required ProductUnitDto unit, required bool compact /* iPhone */, required VoidCallback onToggle, required VoidCallback onDelete})` dùng `MenuAnchor` (Material). Nút ⋮ `Key('btn_expand_conversion_unit_<id>')`, `Semantics(label: 'Thao tác <tên>')`, icon `moreVert`. Mục: "Tắt đơn vị" / "Bật đơn vị" (`btn_toggle_conversion_unit_<id>`), "Xoá" chữ `danger` (`btn_delete_conversion_unit_<id>`). Web (← `.t2un-menu`): rộng tối thiểu 180, đệm 6, viền bo 12, bóng `0 8 24 α.12`, mục cao 40 đệm 0/12 `bodyDefault` w500, không icon, hover `neutral50` / `surfaceDanger`. iPhone (← `.t2um-menu`): rộng tối thiểu 180, đệm dọc 4, viền bo 8, bóng `VShadows.e3`, mục cao 44 đệm 0/14 khe 10, icon 18 (`VIcons.ban` / `VIcons.play`, `VIcons.delete`) `textSecondary` / `danger`. Bỏ `ProductConversionUnitItem` (thẻ "giữ để mở", nút "Đóng"). Chọn mục → đóng menu → sheet xác nhận như cũ | Prototype chốt web 2026-12-01, iPhone 2026-12-03; TH-02 US-04.3 FR-01 sửa theo |
| Q10 | **Sửa kèm — chân "Lưu thay đổi" màn đơn vị làm mất chữ đang gõ**: hiện nút chỉ `pop` (`product_measurement_units_bottom_bar.dart`) dù bật khi đang gõ ĐVT cơ sở ⇒ bấm là **mất ĐVT vừa gõ**. Mới: bật khi `unitsFooterSaveEnabled(persisted, editingBase, baseInput, baseName, adding, convName)` (= `unitsSaveEnabled` của prototype, thêm "đang thêm quy đổi đã gõ tên"); bấm → đang nhập ĐVT cơ sở khác tên cũ ⇒ chạy đúng luồng nút "Lưu" trong thẻ rồi **đóng khi `saveStatus == success`**; đang thêm quy đổi có tên ⇒ chạy luồng "Thêm" rồi đóng khi `unitMutationStatus == success`; lỗi kiểm tra / máy chủ ⇒ toast như nút trong thẻ, **không** đóng; còn lại ⇒ `pop`. Cờ `_closeAfterSave` trong State, listener `pop` khi thành công. "Huỷ" vẫn `pop` không hỏi (như F3 Q20: chỉ SP-08 hỏi). Web: chân `ProductFormDialogFooter` cùng luật; iPhone: `ProductFormBottomBar` | Prototype ca `edit-base` ghi "hai nút lưu cho một việc"; prototype `unitsSaveEnabled` sửa theo (Q24) |
| Q11 | **Sửa kèm — tải đơn vị lỗi bị nuốt**: `loadProductUnits` đang `catch (_) {}` ⇒ lỗi mạng hiện "Chưa có đơn vị quy đổi." (sai), sản phẩm đã có ĐVT có thể hiện "Chưa thiết lập". State thêm `unitsStatus` (`initial/loading/success/failure`) + `unitsError`; `init` → `loading`; lỗi → `failure` + `catalogErrorMessage(e)`; `retry()` gọi lại `loadProductUnits` + `loadTenantUnits`. Thân (cả 2 khuôn): `loading` → vòng 36 giữa (web `SizedBox(height 160)`); `failure` → `_RetryBody` (← `retryBody`: câu `bodyDefault` w500 `textSecondary` canh giữa, khe 16, `VButton.secondary` "Thử lại"; `AppException.isNoPermission` → không nút, như F1 Q11), web **không chân**. Lỗi `loadTenantUnits` (gợi ý tên) vẫn im lặng | Ca prototype mới `units__error` (Q24) |
| Q12 | **SP-11 web** (← `basePriceBody`, `.t2bp`): lưới 3 cột `[1fr, 24, 1fr]` khe 12 canh đáy — [nhãn "Giá cơ sở hiện tại" `bodyDefault` 14/20 w600 `textPrimary` lề dưới 8; ô chỉ đọc cao 44 đệm 0/12 viền `borderDefault` bo 8 nền `VColors.neutral50` chữ w600 `textSecondary` số đều: tiền / "—"] · icon `arrowForward` 18 `textMuted` giữa ô 44 · [nhãn "Giá cơ sở mới (đ / 1 <ĐVT>)" cùng kiểu; `VMoneyField` gợi ý "Ví dụ: 45,000", hậu tố "đ / <ĐVT>"]; khe 8; "Giá cơ sở luôn gắn với đơn vị cơ sở của sản phẩm (<ĐVT>)." `bodySmall` `textSecondary`. Chưa có ĐVT: khung viền đứt (Q16) | `pcc-web.js:205-214`, `t2.css:917-922`; ảnh `proto-base-price__*-1280` |
| Q13 | **SP-11 iPhone** (← `basePriceRows`, `.t2bm`): khối bo 12 viền nền `surface`, 3 dòng cao tối thiểu 52 đệm 6/16 khe 12 gạch giữa, nhãn `bodyDefault` `textSecondary`: "Giá hiện tại" \| tiền w600 `textSecondary`; "Giá mới" \| ô nhập (← `.t2bm-in`: rộng tối thiểu 150, đệm 8/12, viền 1 `primary` + viền ngoài 3 `surfaceBrand`, bo 8; `TextField` không khung, `inputFormatters: [VMoneyInputFormatter()]`, chữ 17 w600 canh phải, gợi ý "Ví dụ: 45,000" w400 `textMuted`, hậu tố "đ / <ĐVT>" `caption` `textSecondary` khe 6; `Key('input_base_price_amount')`); "Thay đổi" \| `basePriceChangeText` (Q14): tăng `success` w600, giảm `danger` w600, "—" / "Chưa đổi" w500 `textMuted`. Khe 12, câu ghi chú `caption` 12/17 `textMuted` lề trái 4. Chân `ProductFormBottomBar` trong thân (giữ). Chưa có ĐVT: khung viền đứt | `sub.js` `basePriceRows`, `t2.css:1336-1350`; ảnh `proto-base-price__*-390` |
| Q14 | `({String text, PriceChangeTone tone}) basePriceChangeText(double? current, int? next)`: thiếu một trong hai → ("—", muted); bằng → ("Chưa đổi", muted); `current == 0` → ("+<tiền>", up), không % (**mặc định Claude chọn** — prototype chia cho 0); còn lại "+5,000 đ (+6,3%)" / "−8,000 đ (−10%)" — dấu trừ U+2212, % làm tròn 1 chữ số thập phân, dấu phẩy, bỏ ",0". **Review 2026-12-08 (người dùng chốt C — giữ dấu phẩy):** tiền dùng `formatCatalogCurrency` (= `VMoneyValidator.format`, phân cách nghìn **dấu phẩy** "80,000 đ" như app hiện tại và F5; prototype vẽ dấu chấm) — mọi kỳ vọng tiền trong test plan này viết dấu phẩy. Hàm đặt ở `presentation/utils/product_price_text.dart` (không ở `logic/`: `formatCatalogCurrency` nằm ở `presentation/`, `logic` không được import `presentation`) | `sub.js` `basePriceRows` |
| Q15 | **SP-12 web** (← `priceBandsBody`, `.t2pb*`): "ĐƠN VỊ & KHUNG GIÁ BÁN" `bodySmall` w700 `textSecondary` lề dưới 12; bảng viền bo 12 cắt góc; hàng đầu cao 40 nền `neutral50` `caption` w600 `textSecondary` ("Đơn vị", "Giá cơ sở", "Giá niêm yết", "Giá sàn", ""); hàng: cột `[1.4, 1, 1, 1 flex, 96]` khe 12, cao tối thiểu 56, đệm 8/12/8/16, gạch giữa; ô đơn vị: tên w600 + dòng phụ `caption` w500 `textSecondary` ("Đơn vị cơ sở", "Đã cấu hình – chờ Giá cơ sở" (Q17), "Đơn vị ngừng hoạt động"); số canh phải `bodyDefault` w500 số đều, "Giá niêm yết" w700, thiếu "—" `textMuted`; nút cao 32 đệm 0/12 viền `borderStrong` bo `button` nền `surface` `bodySmall` w600 "Sửa" (hover `neutral50`) hoặc "Thiết lập" (viền `borderBrand`, nền `surfaceBrand`, chữ `textBrand`). Đơn vị tắt: nền `neutral50`, tên `textSecondary`, cột 2…5 gộp canh phải nhãn "Không hoạt động" (nền `surface`, viền trong 1 `borderDefault`, `textSecondary`, `labelSmall`). Đang tải: `SizedBox(160, Center(vòng 36))`; lỗi: câu `bodyDefault` w500 `textPrimary` canh giữa + khe 16 + `VButton.secondary` "Thử lại" cao 40 (lề dọc 24); rỗng: "Chưa có đơn vị bán nào." | `pcc-web.js:216-229`, `t2.css:923-946`; ảnh `proto-price-bands__*-1280` |
| Q16 | **SP-12 iPhone** (← nhánh `group`, `.t2kb*`): thân đệm 16/16/32, nhóm cách 18; tiêu đề nhóm 15 w700 `textPrimary` lề 0/4/8 (+ " · đơn vị cơ sở" `caption` w400 `textSecondary`); khối bo 12 viền nền `surface`: "Giá cơ sở" / "Giá niêm yết" / "Giá sàn" (cao tối thiểu 46, đệm 8/16, nhãn `bodyDefault` `textSecondary`, giá w600 số đều; thiếu "Chưa có" w500 `warning`; chờ "Chờ giá cơ sở" cùng kiểu (Q17)) + dòng "Sửa khung giá" / "Thiết lập khung giá" w600 `textBrand` + `chevronRight` 18 `textMuted` (cả dòng `InkWell`, đệm phải 8). Đơn vị tắt: tiêu đề + nhãn "Không hoạt động" (nền `neutral150`, `textSecondary`), khối một dòng nền `neutral50` cao 52 "Đơn vị ngừng hoạt động — không bán được." `caption` `textSecondary`. Đang tải: vòng giữa; lỗi: `_RetryBody`; chưa có ĐVT: khung viền đứt + `ProductFormBottomBar` lưu luôn mờ (**giữ như prototype**) | `sub.js` `priceBandsPage`, `t2.css:1351-1365`; ảnh `proto-price-bands__*-390` |
| Q17 | **Sửa kèm — khung chờ giá cơ sở** (TH-02 US-06.2 / SP04-E07 "Đã cấu hình – chờ Giá cơ sở"). **Sửa ở review 2026-12-08** (bản trước giả định khung chờ có giá NULL — sai): từ `20260722001_catalog_pending_automatic_price_bands.sql` khung tự động chờ lưu **giá 0** (`materialization_check` bắt `list_price_* is not null`; `customConfig` khi chưa có giá cơ sở → list / floor = 0; `ruleBased` khi chưa có giá cơ sở **hoặc** chưa có khung cửa hàng đang hoạt động → 0, `store_price_rule_id` null) ⇒ hiện `isMissing` = false, nút đã là "Sửa", SP-13 đã mở với `isNewPriceBand: false`; **lỗi thật là hiện "0 đ"** ở cả 3 cột giá. Mới: `bool get isPending => isActive && (sourceType == customConfig \|\| sourceType == ruleBased) && (listAfterVat ?? 0) == 0` trên `ProductUnitPriceBandRowDto`; khung chờ: giá niêm yết / sàn hiện "—" (web) / "Chờ giá cơ sở" (iPhone), web dòng phụ "Đã cấu hình – chờ Giá cơ sở", nút "Sửa". `ruleBased` chờ mà `basePrice != null` (thiếu khung cửa hàng, không thiếu giá cơ sở) → dòng phụ "Chờ khung giá cửa hàng" / iPhone "Chờ khung cửa hàng" (**mặc định Claude chọn** — prototype chỉ vẽ ca chờ giá cơ sở). SP-13 giữ `isNewPriceBand: row.isMissing`; khung chờ truyền `currentListAfterVat` / `currentFloorAfterVat` = null (không mồi ô thủ công bằng 0) | Ca prototype mới `price-bands__pending` (Q29) |
| Q18 | Thứ tự dòng SP-12: `sortedPriceBandRows(rows)` — đơn vị cơ sở, rồi đang hoạt động, rồi đã tắt; trong nhóm giữ thứ tự máy chủ (TH-02 US-06.2 FR-03 "Đơn vị đã tắt nằm cuối"). Cột "Giá cơ sở": `row.basePrice ?? (row.isBaseUnit ? data.basePrice : null)` (**sửa kèm** — fallback cũ lấy giá / ĐVT cơ sở gán cho cả "thùng"). **Review 2026-12-08:** (a) RPC `list_product_unit_price_bands` (bản mới nhất `20260717003`) lọc `pu.is_active = true` ⇒ máy chủ **không trả** đơn vị đã tắt. **Người dùng chốt 2026-12-08: A — giữ RPC, không migration.** Vẫn vẽ nhánh "Đơn vị tắt" ở Q15 / Q16 và thứ tự "rồi đã tắt" theo prototype (rẻ, đúng TH-02 nếu sau này RPC trả), test bằng DTO giả; ghi lệch đã biết ở TH-02 US-06.2 FR-03 (Task 6). (b) Giá sàn: khung tự động (`customConfig` / `ruleBased`) không có tỷ lệ sàn được lưu sàn = 0 ⇒ `floorAfterVat == 0 && sourceType != manual` coi như **không có sàn** ("—" web, "Chưa có" iPhone), không hiện "0 đ" | TH-02 |
| Q19 | **SP-13 web** (← `editBandBody` + `editBandParts`, `.t2eb*`): ô giá cơ sở (đệm 12/16 viền bo 8 nền `neutral50`: ["Giá cơ sở" w600, "1 <đơn vị>" `bodySmall` `textSecondary`] \| tiền 16/24 w700 số đều, `basePrice <= 0` → "—"); khe 16; "Cách tính" `bodyDefault` 14/20 w600; khe 8; `ProductSegmentedChoice(style: web)` (← `.t2eb-seg`: đệm 3 khe 2 viền `borderStrong` bo 8 nền `neutral50`; ô giãn cao 36 bo 6 `bodySmall` w600 `textSecondary` 1 dòng; chọn: nền `surface`, chữ `textBrand`, bóng `0 1 2 α.08` + viền 1 `borderDefault`) 3 lựa chọn "Theo khung giá cửa hàng" / "Tự động riêng theo cấu hình" / "Nhập thủ công"; khe 8; mô tả của lựa chọn `bodySmall` `textSecondary`; khe 16; khối chi tiết (đệm 16 viền bo 8 nền `surface`) theo `editBandParts`: cửa hàng — "Khung của cửa hàng đang áp dụng", 2 hàng % (chữ thường), gạch, 2 hàng giá (w700); không áp được → câu Q22; tự động riêng — "Nhập cấu hình tính toán", nhãn `bodySmall` w500 `textPrimary` + hàng [ô `%` rộng 120, khe 12, "= <tiền>" / "= —"] ×2 (lỗi sàn dưới ô, Q21), gạch, "Giá niêm yết (dự kiến)" / "Giá sàn (dự kiến)" w700, hộp ghi chú (đệm 12 viền bo 4 nền `background` `bodySmall` w500); thủ công — "Nhập giá thủ công", hàng [nhãn flex 2 \| `VMoneyField` canh phải flex 3, hậu tố "đ"] ×2 (lỗi sàn dưới ô), hộp ghi chú | `pcc-web.js:230-236`, `sub.js` `editBandParts`, `t2.css:947-961, 461-486`; ảnh `proto-edit-band__*-1280` |
| Q20 | **SP-13 iPhone** (← `editBandMobile`, `.t2ek*`): dòng giá cơ sở (cao tối thiểu 52 đệm 6/16 viền bo 12 nền `surface`: "Giá cơ sở " `bodyDefault` `textSecondary` + "/ 1 <đơn vị>" `caption` \| tiền 16 w700); tiêu đề phần `bodySmall` w700 `textSecondary` lề 20/4/8 ("Cách tính", "Giá áp dụng", "Tỷ lệ so với giá cơ sở", "Giá dự kiến", "Giá nhập"); `ProductSegmentedChoice(style: iphone)` (← `.t2ek-seg`: lưới 3 khe 2 đệm 3 bo 10 nền `neutral150`; ô cao 36 bo 8 `bodySmall` w600 `textSecondary`; chọn nền `surface` chữ `textPrimary` bóng `0 1 2 α.08`) "Giá cửa hàng" / "Tự động riêng" / "Thủ công"; mô tả lề 8/4/0. Khối dòng (bo 12 viền nền `surface`, dòng cao tối thiểu 60 đệm 10/16 khe 12): cửa hàng — ["Giá niêm yết" w600, `percentOverBase` (Q23) `caption`] \| tiền 16 w700; tự động riêng — hai cột khe 12 [nhãn `bodySmall` w600 lề dưới 6 + ô `%`] rồi "Giá dự kiến" như trên; thủ công — dòng [nhãn w600 giãn \| ô tiền rộng 170 hậu tố "đ"] (lỗi sàn: dòng dưới `bodySmall` w500 `danger` đệm 0/16/10). Ghi chú cuối (khe 8, icon `info` 16 `textMuted`, `caption` 12/17 `textSecondary`, lề 12/4/0). Không áp được khung cửa hàng → khối `.t2ek-warn` (đệm 12/16 viền bo 12 nền `neutral50`, icon `info` 16 + câu `bodyDefault` w500 `textSecondary`). Chân `ProductFormBottomBar` (`btn_price_band_save`) | `sub.js` `editBandMobile`, `t2.css:1366-1387, 1574-1577`; ảnh `proto-edit-band__*-390` |
| Q21 | **Sửa kèm — sàn > niêm yết không nói lý do** (TH-02 US-06.3 AC-01, AC-02): `canSubmit` chỉ trả `false`. Thêm `String? get floorError` vào `EditProductUnitPriceBandLoaded`: thủ công `floor > list` → "Giá sàn không được lớn hơn giá niêm yết."; tự động riêng `floorMargin > listMargin` → "Tỷ lệ giá sàn không được lớn hơn tỷ lệ giá niêm yết." (câu có sẵn ở `catalog_rules.dart`, `catalog_error_messages.dart`). Hiện dưới ô sàn cả 2 khuôn, ô sàn viền `danger` | Ca prototype mới `edit-band__floor-error` |
| Q22 | **Sửa kèm — không áp được khung cửa hàng: nói lý do và lưu khung chờ** (**người dùng chốt 2026-12-08: B — cho lưu khung chờ**, theo KI-22 "sửa ở SP-13 thì lưu khung chờ"). Hiện `!suggestion.canSuggest` ⇒ "Lưu thay đổi" mờ, ô "—", `unavailableReason` (chữ hệ thống "Tenant chưa có Store Price Rule") không hiện. Máy chủ: `apply_store_price_rule` (bản mới nhất `20260717007`) ném `missing_base_price` / `store_price_rule_not_found` / `store_price_rule_inactive`; từ `20260722001` `set_product_unit_price_band(p_source_type => 'ruleBased')` lưu khung cửa hàng chờ (giá 0, tự tính khi có giá cơ sở và khung cửa hàng đang hoạt động). Mới: (a) `String? storeRuleUnavailableMessage(EditProductUnitPriceBandLoaded s)` (null khi `canSuggest`): `s.suggestionFailed` → "Không thể tải gợi ý giá." (**chặn lưu** — không biết trạng thái máy chủ); `basePrice <= 0` → "Chưa có Giá cơ sở. Khung sẽ được lưu và tự tính giá khi có Giá cơ sở."; `storePriceRuleId == null` → "Cửa hàng chưa cấu hình khung giá. Khung sẽ được lưu và tự tính giá khi cửa hàng có khung giá."; còn lại → "Khung giá cửa hàng đang không hoạt động. Khung sẽ được lưu và tự tính giá khi khung giá cửa hàng hoạt động lại." (**mặc định Claude chọn** — câu). Hiện như câu ghi chú (web hộp ghi chú, iPhone `.t2ek-warn`), không phải lỗi. State thêm `bool suggestionFailed` (nhánh `catch` của `loadInitialData`). (b) `canSubmit` nhánh `storeRule`: `canSuggest || !suggestionFailed` (giữ luật `isNewPriceBand` / `hasChanges`). (c) `save()` nhánh `storeRule`: `canSuggest` → `applyStorePriceRule` như cũ; không → `setUnitPriceBand(sourceType: ruleBased)` không giá, không tỷ lệ. `checkUnitPriceBand` (`logic/catalog_rules.dart:385-391`, đang ném "Vui lòng dùng lệnh áp dụng khung giá cửa hàng." cho `ruleBased`) đổi: nhận `ruleBased` khi mọi giá và tỷ lệ đều null, có giá / tỷ lệ → ném như cũ. (d) Ghi đè: `set_product_unit_price_band` **không** hỏi ghi đè như `apply_store_price_rule` ⇒ khung hiện tại là `manual` có giá (`row.sourceType == manual && !row.isMissing`) thì cubit phát `EditProductUnitPriceBandNeedsOverwriteConfirm(existingListAfterVat: row.listAfterVat, existingFloorAfterVat: row.floorAfterVat)` trước khi gọi (cùng sheet `showPriceBandOverwriteDialog`); `confirmOverwrite` → gọi `setUnitPriceBand`. Cubit nhận thêm `currentSourceType`, `currentListAfterVat`, `currentFloorAfterVat` đã có ở `loadInitialData` — lưu lại trong state để dùng. Lệch prototype `edit-band__store-unavailable` (vẽ nút lưu mờ): web đã chốt nên **không sửa prototype**, ghi ở "Lệch có chủ đích" | KI-22; ca prototype `edit-band__store-unavailable` |
| Q23 | `String? percentOverBase(int? price, double base)`: `base <= 0 \|\| price == null` → null (ẩn dòng phụ); còn lại `'${sign}${n}% so với giá cơ sở'`, `n = ((price / base - 1) * 100).round().abs()`, dấu "+" / "−" (U+2212). Tự động riêng chưa có giá cơ sở: giá "—", không dòng phụ, ghi chú "Cấu hình sẽ được lưu và tự tính giá khi có Giá cơ sở." (giữ câu hiện có) | `sub.js` `editBandMobile` `pct` |
| Q24 | **Sửa kèm — tỷ lệ hiện sai**: `_syncController` (`price_band_calculation_type_selector.dart`) đổi `0` thành ô trống và làm tròn thập phân (12,5 % hiện "13" nhưng tính theo 12,5) ⇒ mở khung có sàn 0 % thấy ô trống. Mới: `formatMarginInput(double?)` (null → "", số nguyên → "25", lẻ → "12,5" tối đa 2 chữ số — **review 2026-12-08:** cài bằng `toStringAsFixed(2)` rồi bỏ số 0 cuối và dấu thập phân thừa, **không** kiểm "là số nguyên" trước: `0.07 * 100 = 7.000000000000001` phải ra "7"; cùng cách `createPercentText` của T2-F5 Q14 — dùng chung một hàm nếu F5 làm trước; cubit làm tròn `initialCustom*Margin` 2 chữ số để gõ lại "7" không thành `hasChanges`) và `parseMarginInput(String)` (nhận "12,5" và "12.5"; rỗng → null); controller tỷ lệ / tiền chuyển lên State trang (một State cho 2 khuôn như F3 Q4), chỉ đặt giá trị đầu khi `Loaded` lần đầu — **không** ghi lại controller trong `build` | Thấy khi viết plan |
| Q25 | **"Cách tính" là nút phân đoạn ở cả 2 khuôn** (bỏ `VChoiceList` 3 ô radio có mô tả): `ProductSegmentedChoice<T>({required List<(T, String)> options, required T selected, required ValueChanged<T> onChanged, required ProductSegmentStyle style})` (`widgets/price/product_segmented_choice.dart`), `Semantics(inMutuallyExclusiveGroup)` + `selected`. Không dùng `VSegmentedControl` (cao 44, chữ tối, không có kiểu viền web) | Prototype chốt 2 khổ |
| Q26 | **Sheet xác nhận rẽ `isWideLayout`, không `showVAdaptiveSheet`** (đổi ở 1024 → cửa sổ 840–1023 ra sheet đáy dưới hộp thoại): `ProductConversionUnitDeactivate/Reactivate/DeleteConfirmDialog.show`, `ProductConversionUnitDeleteBlockedDialog.show` → rộng `showDialog(builder: VSheetDialog(title: <giữ>, child: <giữ>))`, hẹp `showVBottomSheet(title, child)`. `showPriceBandOverwriteDialog` → rộng `showDialog(VSheetDialog(child: …))` **không tiêu đề** (tiêu đề tự vẽ trong nội dung, prototype "hộp thoại không tiêu đề + nút Đóng góc"), hẹp `showVBottomSheet`. Chữ, màu nút, `Key` giữ ("Bật" đỏ, "Tắt đơn vị" xanh — README điểm 81, giữ như prototype) | Như F2 Q17, F3 Q21 |
| Q27 | Toast, câu kiểm tra, luồng chặn xoá → "Tắt đơn vị" giữ nguyên. Lưu SP-11 / SP-13 thành công: toast rồi `pop` (giữ); web toast mặc định `VToast` góc phải dưới | Giữ hành vi |
| Q28 | Bỏ: `product_conversion_unit_item.dart`, `product_measurement_units_bottom_bar.dart` (thay bằng chân theo khuôn, Q10), `price_band_calculation_type_selector.dart`, `price_band_store_rule_section.dart`, `price_band_custom_config_section.dart`, `price_band_manual_section.dart` (thân mới ở `widgets/price/`, `widgets/units/`) | Thay bằng widget mới |
| Q29 | Sửa prototype 2026-12-07 khi viết plan (web đã chốt — **báo người dùng**): `main.js` nhánh `units` / `units-sheet` / `base-price` / `price-bands` / `edit-band` dùng `WIDE` (840) thay `DESKTOP` (1024); `unitsSaveEnabled` thêm "đang thêm quy đổi đã gõ tên" (Q10); `retryBody` + ca `units__error`, `price-bands__error` có "Thử lại" (Q11, Q15); ca `price-bands__pending` (Q17), `edit-band__floor-error` (Q21), `edit-band__store-unavailable` (Q22); CSS `.t2pb-err`, `.t2ek-err`, `.t2ek-warn` (`t2.css:1572-1577`). `node --test tests/t2.test.mjs` xanh (13 ca); chụp lại 60 ảnh, 0 lỗi | Thống nhất 840 (F1…F3); Q10, Q11, Q15, Q17, Q21, Q22 |

## Ảnh

Nguồn: `tools/proto-final/` chụp lại 2026-12-07 sau Q29 (`node tools/capture.mjs units|base-price|price-bands|edit-band`, 30 ca × 2 khổ, 0 lỗi); 900 chụp bằng `&w=900`. Cột Flutter: golden Task 6.

| Ca | Proto 390 | Flutter 390 | Proto 1280 | Flutter 1280 |
|---|---|---|---|---|
| units__default | ![](img/T2-F4/proto-units__default-390.png) | ![](img/T2-F4/flutter-units__default-390.png) | ![](img/T2-F4/proto-units__default-1280.png) | ![](img/T2-F4/flutter-units__default-1280.png) |
| units__no-base | ![](img/T2-F4/proto-units__no-base-390.png) | ![](img/T2-F4/flutter-units__no-base-390.png) | ![](img/T2-F4/proto-units__no-base-1280.png) | ![](img/T2-F4/flutter-units__no-base-1280.png) |
| units__edit-base | ![](img/T2-F4/proto-units__edit-base-390.png) | ![](img/T2-F4/flutter-units__edit-base-390.png) | ![](img/T2-F4/proto-units__edit-base-1280.png) | ![](img/T2-F4/flutter-units__edit-base-1280.png) |
| units__no-conv | ![](img/T2-F4/proto-units__no-conv-390.png) | ![](img/T2-F4/flutter-units__no-conv-390.png) | ![](img/T2-F4/proto-units__no-conv-1280.png) | ![](img/T2-F4/flutter-units__no-conv-1280.png) |
| units__adding | ![](img/T2-F4/proto-units__adding-390.png) | ![](img/T2-F4/flutter-units__adding-390.png) | ![](img/T2-F4/proto-units__adding-1280.png) | ![](img/T2-F4/flutter-units__adding-1280.png) |
| units__expanded | ![](img/T2-F4/proto-units__expanded-390.png) | ![](img/T2-F4/flutter-units__expanded-390.png) | ![](img/T2-F4/proto-units__expanded-1280.png) | ![](img/T2-F4/flutter-units__expanded-1280.png) |
| units__expanded-off | ![](img/T2-F4/proto-units__expanded-off-390.png) | ![](img/T2-F4/flutter-units__expanded-off-390.png) | ![](img/T2-F4/proto-units__expanded-off-1280.png) | ![](img/T2-F4/flutter-units__expanded-off-1280.png) |
| units__toast-added | ![](img/T2-F4/proto-units__toast-added-390.png) | ![](img/T2-F4/flutter-units__toast-added-390.png) | ![](img/T2-F4/proto-units__toast-added-1280.png) | ![](img/T2-F4/flutter-units__toast-added-1280.png) |
| units__toast-error | ![](img/T2-F4/proto-units__toast-error-390.png) | ![](img/T2-F4/flutter-units__toast-error-390.png) | ![](img/T2-F4/proto-units__toast-error-1280.png) | ![](img/T2-F4/flutter-units__toast-error-1280.png) |
| units__error | ![](img/T2-F4/proto-units__error-390.png) | ![](img/T2-F4/flutter-units__error-390.png) | ![](img/T2-F4/proto-units__error-1280.png) | ![](img/T2-F4/flutter-units__error-1280.png) |
| units-sheet__deactivate | ![](img/T2-F4/proto-units-sheet__deactivate-390.png) | ![](img/T2-F4/flutter-units-sheet__deactivate-390.png) | ![](img/T2-F4/proto-units-sheet__deactivate-1280.png) | ![](img/T2-F4/flutter-units-sheet__deactivate-1280.png) |
| units-sheet__reactivate | ![](img/T2-F4/proto-units-sheet__reactivate-390.png) | ![](img/T2-F4/flutter-units-sheet__reactivate-390.png) | ![](img/T2-F4/proto-units-sheet__reactivate-1280.png) | ![](img/T2-F4/flutter-units-sheet__reactivate-1280.png) |
| units-sheet__delete | ![](img/T2-F4/proto-units-sheet__delete-390.png) | ![](img/T2-F4/flutter-units-sheet__delete-390.png) | ![](img/T2-F4/proto-units-sheet__delete-1280.png) | ![](img/T2-F4/flutter-units-sheet__delete-1280.png) |
| units-sheet__delete-blocked | ![](img/T2-F4/proto-units-sheet__delete-blocked-390.png) | ![](img/T2-F4/flutter-units-sheet__delete-blocked-390.png) | ![](img/T2-F4/proto-units-sheet__delete-blocked-1280.png) | ![](img/T2-F4/flutter-units-sheet__delete-blocked-1280.png) |
| base-price__default | ![](img/T2-F4/proto-base-price__default-390.png) | ![](img/T2-F4/flutter-base-price__default-390.png) | ![](img/T2-F4/proto-base-price__default-1280.png) | ![](img/T2-F4/flutter-base-price__default-1280.png) |
| base-price__dirty | ![](img/T2-F4/proto-base-price__dirty-390.png) | ![](img/T2-F4/flutter-base-price__dirty-390.png) | ![](img/T2-F4/proto-base-price__dirty-1280.png) | ![](img/T2-F4/flutter-base-price__dirty-1280.png) |
| base-price__empty | ![](img/T2-F4/proto-base-price__empty-390.png) | ![](img/T2-F4/flutter-base-price__empty-390.png) | ![](img/T2-F4/proto-base-price__empty-1280.png) | ![](img/T2-F4/flutter-base-price__empty-1280.png) |
| base-price__no-unit | ![](img/T2-F4/proto-base-price__no-unit-390.png) | ![](img/T2-F4/flutter-base-price__no-unit-390.png) | ![](img/T2-F4/proto-base-price__no-unit-1280.png) | ![](img/T2-F4/flutter-base-price__no-unit-1280.png) |
| base-price__saving | ![](img/T2-F4/proto-base-price__saving-390.png) | ![](img/T2-F4/flutter-base-price__saving-390.png) | ![](img/T2-F4/proto-base-price__saving-1280.png) | ![](img/T2-F4/flutter-base-price__saving-1280.png) |
| price-bands__default | ![](img/T2-F4/proto-price-bands__default-390.png) | ![](img/T2-F4/flutter-price-bands__default-390.png) | ![](img/T2-F4/proto-price-bands__default-1280.png) | ![](img/T2-F4/flutter-price-bands__default-1280.png) |
| price-bands__loading | ![](img/T2-F4/proto-price-bands__loading-390.png) | ![](img/T2-F4/flutter-price-bands__loading-390.png) | ![](img/T2-F4/proto-price-bands__loading-1280.png) | ![](img/T2-F4/flutter-price-bands__loading-1280.png) |
| price-bands__no-unit | ![](img/T2-F4/proto-price-bands__no-unit-390.png) | ![](img/T2-F4/flutter-price-bands__no-unit-390.png) | ![](img/T2-F4/proto-price-bands__no-unit-1280.png) | ![](img/T2-F4/flutter-price-bands__no-unit-1280.png) |
| price-bands__error | ![](img/T2-F4/proto-price-bands__error-390.png) | ![](img/T2-F4/flutter-price-bands__error-390.png) | ![](img/T2-F4/proto-price-bands__error-1280.png) | ![](img/T2-F4/flutter-price-bands__error-1280.png) |
| price-bands__pending | ![](img/T2-F4/proto-price-bands__pending-390.png) | ![](img/T2-F4/flutter-price-bands__pending-390.png) | ![](img/T2-F4/proto-price-bands__pending-1280.png) | ![](img/T2-F4/flutter-price-bands__pending-1280.png) |
| edit-band__store | ![](img/T2-F4/proto-edit-band__store-390.png) | ![](img/T2-F4/flutter-edit-band__store-390.png) | ![](img/T2-F4/proto-edit-band__store-1280.png) | ![](img/T2-F4/flutter-edit-band__store-1280.png) |
| edit-band__custom | ![](img/T2-F4/proto-edit-band__custom-390.png) | ![](img/T2-F4/flutter-edit-band__custom-390.png) | ![](img/T2-F4/proto-edit-band__custom-1280.png) | ![](img/T2-F4/flutter-edit-band__custom-1280.png) |
| edit-band__manual | ![](img/T2-F4/proto-edit-band__manual-390.png) | ![](img/T2-F4/flutter-edit-band__manual-390.png) | ![](img/T2-F4/proto-edit-band__manual-1280.png) | ![](img/T2-F4/flutter-edit-band__manual-1280.png) |
| edit-band__floor-error | ![](img/T2-F4/proto-edit-band__floor-error-390.png) | ![](img/T2-F4/flutter-edit-band__floor-error-390.png) | ![](img/T2-F4/proto-edit-band__floor-error-1280.png) | ![](img/T2-F4/flutter-edit-band__floor-error-1280.png) |
| edit-band__store-unavailable | ![](img/T2-F4/proto-edit-band__store-unavailable-390.png) | ![](img/T2-F4/flutter-edit-band__store-unavailable-390.png) | ![](img/T2-F4/proto-edit-band__store-unavailable-1280.png) | ![](img/T2-F4/flutter-edit-band__store-unavailable-1280.png) |
| edit-band__overwrite | ![](img/T2-F4/proto-edit-band__overwrite-390.png) | ![](img/T2-F4/flutter-edit-band__overwrite-390.png) | ![](img/T2-F4/proto-edit-band__overwrite-1280.png) | ![](img/T2-F4/flutter-edit-band__overwrite-1280.png) |

Bề ngang khác:

| Ca | Prototype | Flutter |
|---|---|---|
| units__default 900 (hộp thoại trên ngăn đè) | ![](img/T2-F4/proto-units__default-900.png) | ![](img/T2-F4/flutter-units__default-900.png) |
| price-bands__default 900 | ![](img/T2-F4/proto-price-bands__default-900.png) | ![](img/T2-F4/flutter-price-bands__default-900.png) |
| edit-band__store 900 | ![](img/T2-F4/proto-edit-band__store-900.png) | ![](img/T2-F4/flutter-edit-band__store-900.png) |

Lệch có chủ đích (ghi khi so ảnh): web ⋮ menu và sheet xác nhận vẽ bằng overlay Flutter (vị trí menu theo `MenuAnchor`, lệch ≤ 8 px chấp nhận); `units__toast-error` giữ toast (lỗi nhập không hiện dưới ô — như prototype); iPhone `price-bands__no-unit` giữ chân lưu mờ (như prototype); tiền hiện "80,000 đ" (dấu phẩy, `formatCatalogCurrency` của app) thay "80.000 đ" của prototype (Q14, người dùng chốt 2026-12-08); `edit-band__store-unavailable` nút lưu **bật** và câu báo "Khung sẽ được lưu …" (prototype vẽ lưu mờ — Q22, người dùng chốt 2026-12-08). Thêm khi so ảnh 2026-12-09: icon dòng đơn vị web là `box` Lucide; toast web là `VToast` rộng hết khung lề 16 (DS); khu phía sau dùng icon ảnh thay ảnh sản phẩm (dữ liệu giả).

## Code prototype (chép nguyên văn)

### Web — thân hộp thoại — `app/pcc-web.js:176-236`

```js
// ---------------------------------------------------------------- SP-09 đơn vị trên web (chốt Impeccable Live 2026-12-01, thay "giữ để mở" của iPhone)
// ĐVT cơ sở là chip xanh + câu "không đổi được"; quy đổi là danh sách gọn (icon, tên + "Đã tắt", "n x <cơ sở>", nút ⋮);
// ⋮ mở menu "Tắt đơn vị | Bật đơn vị" + "Xoá" (đỏ); thêm / nhập ĐVT cơ sở giữ biểu mẫu như iPhone. Chữ như unitsCards (sub.js).
export function unitsBody(s) {
  const has = !!s.base;
  const line = (label) => `<button type="button" class="t2-addline">${icon('plus')}<span>${esc(label)}</span></button>`;
  const save = (label) => `<div class="t2-inlinesave"><button type="button" class="t2-skipbtn">Huỷ</button><button type="button" class="t2-btn t2-btn--primary"><span>${esc(label)}</span></button></div>`;
  let base;
  if (s.editBase) base = `<p class="t2-small">Tên đơn vị cơ sở</p><i class="t2-gap" style="height:8px"></i>${input({ value: s.baseInput, hint: 'hộp, chai, gói, lọ, kg...' })}<i class="t2-gap" style="height:8px"></i><p class="t2-small">Sẽ lưu ở dạng chữ thường: ${esc(s.baseInput.toLowerCase())}</p><i class="t2-gap" style="height:16px"></i>${save('Lưu')}`;
  else if (!has) base = `<p class="t2-body1">Chưa thiết lập (không bắt buộc).</p><i class="t2-gap" style="height:12px"></i>${line('Thiết lập đơn vị cơ sở')}`;
  else base = `<span class="t2un-chip">${esc(s.base)}</span><p class="t2un-note">Đơn vị cơ sở không đổi được sau khi đã đặt.</p>`;
  let conv;
  if (!has) conv = '<p class="t2-body1">Cần đặt đơn vị cơ sở trước khi thêm đơn vị quy đổi.</p>';
  else {
    const row = (u, i) => {
      const menu = s.openIndex === i ? `<div class="t2un-menu" role="menu"><button type="button" role="menuitem">${u.active ? 'Tắt đơn vị' : 'Bật đơn vị'}</button><button type="button" role="menuitem" class="is-danger">Xoá</button></div>` : '';
      return `<div class="t2un-row${u.active ? '' : ' is-off'}"><span class="t2un-ic" aria-hidden="true">${icon('inventory')}</span><span class="t2un-name"><b>${esc(u.name)}</b>${u.active ? '' : '<i>Đã tắt</i>'}</span><span class="t2un-rate">${u.rate} x ${esc(s.base)}</span><button type="button" class="t2un-more${s.openIndex === i ? ' is-on' : ''}" aria-label="Thao tác ${esc(u.name)}" aria-haspopup="menu" aria-expanded="${s.openIndex === i}">${icon('moreVert')}</button>${menu}</div>`;
    };
    const list = s.units.length ? `<div class="t2un-list">${s.units.map(row).join('')}</div>` : (!s.adding ? '<p class="t2-body1">Chưa có đơn vị quy đổi.</p>' : '');
    const form = s.adding
      ? `<div class="t2-row2 t2-row2--16 t2-row2--start"><span class="t2-colfield"><p class="t2-small">Tên đơn vị</p><i class="t2-gap" style="height:8px"></i>${input({ value: s.convName, hint: 'hộp, thùng...' })}</span><span class="t2-colfield"><p class="t2-small">Tỉ lệ (x ${esc(s.base)})</p><i class="t2-gap" style="height:8px"></i>${input({ value: s.convRate, hint: '10' })}</span></div><i class="t2-gap" style="height:8px"></i><p class="t2-small">Sẽ lưu ở dạng chữ thường: ${s.convName.trim() ? esc(s.convName.trim().toLowerCase()) : '—'}</p><i class="t2-gap" style="height:16px"></i>${save('Thêm')}`
      : line('Thêm đơn vị quy đổi');
    conv = `${list}<i class="t2-gap" style="height:12px"></i>${form}`;
  }
  return `<div class="t2un"><section class="t2un-base"><h3>ĐƠN VỊ CƠ SỞ</h3>${base}</section><section><h3>ĐƠN VỊ QUY ĐỔI (${s.units.length})</h3>${conv}</section></div>`;
}

// ---------------------------------------------------------------- SP-11 giá cơ sở trên web (chốt Impeccable Live 2026-12-01): thân của formDialog
// Hai cột so sánh: "Giá cơ sở hiện tại" chỉ đọc (nền xám) → "Giá cơ sở mới (đ / 1 <ĐVT>)" ô tiền có hậu tố; câu ghi chú dưới.
// Chưa có ĐVT cơ sở: khung viền đứt như iPhone. Chữ như basePricePage (sub.js).
export function basePriceBody(s) {
  if (!s.unit) return '<div class="t2-dashed"><p class="t2-body1">Cần thiết lập <b>đơn vị cơ sở</b> cho sản phẩm trước khi nhập giá cơ sở.</p><i class="t2-gap" style="height:8px"></i><p class="t2-small">Giá cơ sở luôn gắn với đơn vị cơ sở của sản phẩm.</p></div>';
  const cur = s.current != null ? money(s.current) : '—';
  const box = input({ value: s.value, hint: 'Ví dụ: 45,000', suffix: `<span class="t2-input__suffix">${esc(`đ / ${s.unit}`)}</span>` });
  return `<div class="t2bp"><div><p class="t2bp-lbl">Giá cơ sở hiện tại</p><div class="t2bp-ro">${esc(cur)}</div></div><span class="t2bp-arrow" aria-hidden="true">${icon('arrowRight')}</span><div><p class="t2bp-lbl">Giá cơ sở mới (đ / 1 ${esc(s.unit)})</p>${box}</div></div><p class="t2-small t2bp-note">Giá cơ sở luôn gắn với đơn vị cơ sở của sản phẩm (${esc(s.unit)}).</p>`;
}

// ---------------------------------------------------------------- SP-12 khung giá bán trên web (chốt Impeccable Live 2026-12-01): thân của formDialog (chỉ xem, không chân)
// Bảng Đơn vị · Giá cơ sở · Giá niêm yết (đậm) · Giá sàn · nút "Sửa" (viền) / "Thiết lập" (xanh nhạt); đơn vị tắt: nền xám + "Không hoạt động".
export function priceBandsBody(s) {
  if (s.loading) return '<div class="t2fd-loading"><span class="t2-spin t2-spin--material"></span></div>';
  if (s.error) return `<div class="t2pb-err"><p>${esc(s.error)}</p><i class="t2-gap" style="height:16px"></i><button type="button" class="t2-btn t2-btn--secondary"><span>Thử lại</span></button></div>`; // T2-F4: thêm "Thử lại"
  if (s.noUnit) return '<div class="t2-dashed"><p class="t2-body1">Cần thiết lập <b>đơn vị cơ sở</b> cho sản phẩm trước khi thiết lập khung giá bán.</p><i class="t2-gap" style="height:8px"></i><p class="t2-small">Khung giá bán được tính theo đơn vị cơ sở của sản phẩm.</p></div>';
  const m = (p) => (p != null ? esc(money(p)) : '<i class="t2pb-none">—</i>');
  // T2-F4: khung đã cấu hình chờ giá cơ sở → dòng phụ "Đã cấu hình – chờ Giá cơ sở", nút "Sửa".
  const unit = (r) => `<span class="t2pb-unit"><b>${esc(r.unit)}</b>${r.isBase ? '<small>Đơn vị cơ sở</small>' : ''}${r.pending ? '<small>Đã cấu hình – chờ Giá cơ sở</small>' : ''}${r.active === false ? '<small>Đơn vị ngừng hoạt động</small>' : ''}</span>`;
  const has = (r) => r.list != null || r.pending;
  const act = (r) => `<button type="button" class="t2pb-act${has(r) ? '' : ' is-setup'}">${has(r) ? 'Sửa' : 'Thiết lập'}</button>`;
  const rows = s.rows.map((r) => (r.active === false
    ? `<div class="t2pb-tr is-off">${unit(r)}<span class="t2pb-offcell">${badge('Không hoạt động', { tone: 'neutral', small: true })}</span></div>`
    : `<div class="t2pb-tr">${unit(r)}<span class="is-num">${m(r.base)}</span><span class="is-num"><b>${m(r.list)}</b></span><span class="is-num">${m(r.floor)}</span>${act(r)}</div>`)).join('');
  return `<p class="t2-caps t2pb-caps">ĐƠN VỊ &amp; KHUNG GIÁ BÁN</p><div class="t2pb-table"><div class="t2pb-tr t2pb-tr--head"><span>Đơn vị</span><span class="is-num">Giá cơ sở</span><span class="is-num">Giá niêm yết</span><span class="is-num">Giá sàn</span><span></span></div>${rows}</div>`;
}

// ---------------------------------------------------------------- SP-13 sửa khung giá một đơn vị trên web (chốt Impeccable Live 2026-12-01): thân của formDialog
// Ô "Giá cơ sở / 1 <ĐVT>" | giá; "Cách tính" là nút phân đoạn 3 lựa chọn + mô tả của lựa chọn đang bật; khối chi tiết (editBandParts.detail).
export function editBandBody(parts, type, unit = 'hộp') {
  const seg = parts.choices.map(([k, l]) => `<button type="button" class="t2eb-seg__o${type === k ? ' is-on' : ''}" aria-pressed="${type === k}">${esc(l)}</button>`).join('');
  const desc = parts.choices.find(([k]) => k === type)[2];
  return `<div class="t2eb-base"><span><b>Giá cơ sở</b><small>1 ${esc(unit)}</small></span><strong>${esc(money(parts.base))}</strong></div><span class="t2-label t2eb-lbl">Cách tính</span><div class="t2eb-seg" role="group" aria-label="Cách tính">${seg}</div><p class="t2eb-desc">${esc(desc)}</p><div class="t2eb-box">${parts.detail}</div>`;
}
```

### Hàm thuần + thử lại — `app/sub.js:16-30, 42-43`

```js

// ---------------------------------------------------------------- hàm thuần (đối chiếu Dart)

/** ProductConversionUnitItem._formatRate: số nguyên → không phần thập phân. */
export const formatRate = (r) => (Number.isInteger(r) ? String(r) : String(r));

/** Store rule section _ratioRow: (giá − giá cơ sở) / giá cơ sở × 100, toStringAsFixed(0) + "%". */
export const ratioText = (price, base) => (base === 0 || price == null ? '—' : `${((price - base) / base * 100).toFixed(0)}%`);

/**
 * ProductMeasurementUnitsBottomBar: bật khi phiên đã lưu gì đó, đang sửa ĐVT cơ sở khác giá trị cũ, hoặc (T2-F4 2026-12-07) đang thêm quy đổi đã gõ tên.
 * T2-F4: bấm "Lưu thay đổi" lưu biểu mẫu đang mở (ĐVT cơ sở / quy đổi) rồi đóng — trước đây chỉ đóng, mất chữ đang gõ.
 */
export const unitsSaveEnabled = ({ persisted, editingBase, input = '', base = '', adding = false, convName = '' }) => persisted || (editingBase && input.trim().toLowerCase() !== base.trim().toLowerCase()) || (adding && convName.trim() !== '');


/** T2-F4 (2026-12-07): lỗi tải màn con — câu xám giữa + "Thử lại" (như PCC .t2-retry). */
export const retryBody = (msg) => `<div class="t2-center"><div class="t2-retry"><p class="t2-centertext">${esc(msg)}</p>${button('Thử lại', { variant: 'secondary' })}</div></div>`;
```

### Trang iPhone + phần dùng chung — `app/sub.js:172-409`

```js
// ---------------------------------------------------------------- SP-09 đơn vị

/**
 * ProductConversionUnitItem: đệm đáy 8; Material (surface | tắt: surfaceAlt) bo 8, viền borderDefault, đệm 12; Row[hộp icon inventory 24 (đệm 8, nền surfaceAlt / borderDefault, bo 8),
 * khe 12, cột (tên bold + [thẻ "Đã tắt"], khe 4, **tên lặp lại** bodySmall), "n x <ĐVT cơ sở>" w600]; dưới: "giữ để mở" caption textMuted phải (chỉ nhấn giữ mới mở);
 * mở → [Tắt đơn vị / Bật đơn vị (viền nhỏ) | khe 8 | Xoá (đỏ nhỏ) | khe 8 | Đóng (chữ xám)].
 */
function convItem(u, base, open = false) {
  const off = !u.active;
  const actions = open
    ? `${gap(12)}<div class="t2-convact">${button(off ? 'Bật đơn vị' : 'Tắt đơn vị', { variant: 'secondary', size: 'small', full: true })}${button('Xoá', { size: 'small', full: true, tone: 'danger' })}${button('Đóng', { variant: 'tertiary', size: 'small', cls: 't2-btn--muted' })}</div>`
    : `${gap(4)}<span class="t2-conv__hint">giữ để mở</span>`;
  return `<div class="t2-conv${off ? ' is-off' : ''}"><div class="t2-conv__row"><span class="t2-conv__ic">${icon('inventory')}</span><span class="t2-conv__text"><span class="t2-conv__name"><b>${esc(u.name)}</b>${off ? '<i>Đã tắt</i>' : ''}</span>${gap(4)}<small>${esc(u.name)}</small></span><b class="t2-conv__rate">${formatRate(u.rate)} x ${esc(base)}</b></div>${actions}</div>`;
}

/** Nút viền tự vẽ (InkWell, viền primary 50%, bo 8, đệm dọc 12) + icon 18 + chữ bodyDefault primary — không phải VButton. */
const outlineAdd = (label) => `<button type="button" class="t2-addline">${icon('plus')}<span>${esc(label)}</span></button>`;

/**
 * VPageScaffold("Đơn vị đo lường", subtitle tên, leading arrowBack). Thẻ "ĐƠN VỊ CƠ SỞ" (nhãn hoa bodySmall bold) và thẻ "ĐƠN VỊ QUY ĐỔI (n)", khe 16.
 * Sửa ĐVT cơ sở / thêm quy đổi: ô VTextField, câu "Sẽ lưu ở dạng chữ thường: …", TextButton "Huỷ" xám + VButton "Lưu" / "Thêm" canh phải.
 * Chân "Lưu thay đổi" chỉ đóng màn — mọi thay đổi đã lưu ngay khi bấm "Lưu" / "Thêm".
 */
/** Thân màn đơn vị (dùng chung trang iPhone và hộp thoại web): [thẻ ĐVT cơ sở, thẻ quy đổi]. */
/** Biểu mẫu nhập ĐVT cơ sở / thêm quy đổi (dùng chung thẻ cũ và bản iPhone). */
const baseEditForm = (s) => `<p class="t2-small">Tên đơn vị cơ sở</p>${gap(8)}${input({ value: s.baseInput, hint: 'hộp, chai, gói, lọ, kg...' })}${gap(8)}<p class="t2-small">Sẽ lưu ở dạng chữ thường: ${esc(s.baseInput.toLowerCase())}</p>${gap(16)}<div class="t2-inlinesave"><button type="button" class="t2-skipbtn">Huỷ</button>${button('Lưu')}</div>`;
const convAddForm = (s) => `<div class="t2-row2 t2-row2--16 t2-row2--start"><span class="t2-colfield"><p class="t2-small">Tên đơn vị</p>${gap(8)}${input({ value: s.convName, hint: 'hộp, thùng...' })}</span><span class="t2-colfield"><p class="t2-small">Tỉ lệ (x ${esc(s.base)})</p>${gap(8)}${input({ value: s.convRate, hint: '10' })}</span></div>${gap(8)}<p class="t2-small">Sẽ lưu ở dạng chữ thường: ${s.convName.trim() ? esc(s.convName.trim().toLowerCase()) : '—'}</p>${gap(16)}<div class="t2-inlinesave"><button type="button" class="t2-skipbtn">Huỷ</button>${button('Thêm')}</div>`;

export function unitsCards(s) {
  const has = !!s.base;
  let baseCard;
  if (s.editBase) {
    baseCard = baseEditForm(s);
  } else if (!has) baseCard = `<p class="t2-body1">Chưa thiết lập (không bắt buộc).</p>${gap(16)}${outlineAdd('Thiết lập đơn vị cơ sở')}`;
  else baseCard = `<b class="t2-unitbase">${esc(s.base)}</b>${gap(4)}<p class="t2-small">Đơn vị cơ sở không đổi được sau khi đã đặt.</p>`;
  let conv;
  if (!has) conv = '<p class="t2-body1">Cần đặt đơn vị cơ sở trước khi thêm đơn vị quy đổi.</p>';
  else {
    const list = s.units.length ? s.units.map((u, i) => convItem(u, s.base, s.openIndex === i)).join('') : (!s.adding ? '<p class="t2-body1">Chưa có đơn vị quy đổi.</p>' : '');
    const form = s.adding
      ? convAddForm(s)
      : outlineAdd('Thêm đơn vị quy đổi');
    conv = `${list}${gap(16)}${form}`;
  }
  return [card(`<p class="t2-caps">ĐƠN VỊ CƠ SỞ</p>${gap(12)}${baseCard}`), card(`<p class="t2-caps">ĐƠN VỊ QUY ĐỔI (${s.units.length})</p>${gap(12)}${conv}`)];
}

/**
 * SP-09 iPhone (chốt Impeccable Live 2026-12-03): "Đơn vị cơ sở" là thẻ xanh nhạt (tên đậm + câu không đổi được);
 * "Đơn vị quy đổi (n)" là một khối dòng: tên (tắt → nhãn "Đã tắt", mờ) · "= n <cơ sở>" · nút ⋮ mở menu "Tắt đơn vị | Bật đơn vị" + "Xoá" đỏ
 * (bỏ "giữ để mở"); dòng cuối "+ Thêm đơn vị quy đổi" chữ xanh. Thêm / nhập ĐVT cơ sở giữ biểu mẫu cũ.
 */
function unitsMobile(s) {
  const has = !!s.base;
  let base;
  if (s.editBase) base = `<div class="t2um-card">${baseEditForm(s)}</div>`;
  else if (!has) base = `<div class="t2um-card"><p class="t2-body1">Chưa thiết lập (không bắt buộc).</p>${gap(16)}${outlineAdd('Thiết lập đơn vị cơ sở')}</div>`;
  else base = `<div class="t2um-base"><b>${esc(s.base)}</b><small>Đơn vị cơ sở không đổi được sau khi đã đặt.</small></div>`;
  let conv;
  if (!has) conv = '<div class="t2um-card"><p class="t2-body1">Cần đặt đơn vị cơ sở trước khi thêm đơn vị quy đổi.</p></div>';
  else {
    const menu = (u) => `<div class="t2um-menu" role="menu"><button type="button" role="menuitem">${icon(u.active ? 'ban' : 'play')}<span>${u.active ? 'Tắt đơn vị' : 'Bật đơn vị'}</span></button><button type="button" role="menuitem" class="is-danger">${icon('trash')}<span>Xoá</span></button></div>`;
    const rows = s.units.map((u, i) => `<li class="${u.active ? '' : 'is-off'}${s.openIndex === i ? ' is-open' : ''}"><span class="t2um-n">${esc(u.name)}${u.active ? '' : '<span class="t2-badge t2-badge--neutral t2-badge--sm">Đã tắt</span>'}</span><span class="t2um-r">= ${u.rate} ${esc(s.base)}</span><button type="button" class="t2um-more" aria-label="Thao tác" aria-expanded="${s.openIndex === i}">${icon('moreVert')}</button>${s.openIndex === i ? menu(u) : ''}</li>`).join('');
    const empty = !s.units.length && !s.adding ? '<li class="t2um-empty">Chưa có đơn vị quy đổi.</li>' : '';
    const form = s.adding
      ? `<li class="t2um-form">${convAddForm(s)}</li>`
      : `<li class="t2um-add">${icon('plus')}<span>Thêm đơn vị quy đổi</span></li>`;
    conv = `<ul class="t2um-list">${rows}${empty}${form}</ul>`;
  }
  return `<section class="t2um-sec"><h2>Đơn vị cơ sở</h2>${base}</section><section class="t2um-sec"><h2>Đơn vị quy đổi (${s.units.length})</h2>${conv}</section>`;
}

export function unitsPage(s, v) {
  const body = `<div class="t2-subscroll t2um">${unitsMobile(s)}</div>`;
  const en = unitsSaveEnabled({ persisted: s.persisted, editingBase: s.editBase, input: s.baseInput || '', base: s.base || '', adding: s.adding, convName: s.convName || '' });
  if (s.error) return page(v, { title: 'Đơn vị đo lường', subtitle: PRODUCT, body: retryBody(s.error) });
  return withToast(page(v, { title: 'Đơn vị đo lường', subtitle: PRODUCT, body, bottomBar: formBar({ enabled: en }) }), v, s.toast);
}
const UNITS = [{ name: 'thùng', rate: 20, active: true }, { name: 'lốc', rate: 5, active: true }, { name: 'két', rate: 24, active: false }];
export function unitsState(k) {
  const b = { base: 'hộp', units: UNITS, openIndex: -1 };
  return {
    default: b, 'no-base': { base: null, units: [] }, 'edit-base': { base: null, units: [], editBase: true, baseInput: 'Hộp' },
    'no-conv': { base: 'hộp', units: [] }, adding: { ...b, adding: true, convName: 'Thùng', convRate: '20', units: UNITS.slice(1) },
    expanded: { ...b, openIndex: 0 }, 'expanded-off': { ...b, openIndex: 2 },
    'toast-added': { ...b, persisted: true, toast: ['success', 'Đã cập nhật đơn vị quy đổi'] },
    'toast-error': { ...b, adding: true, convName: 'hộp', convRate: '1', units: UNITS, toast: ['danger', 'Không thể dùng đơn vị cơ sở làm đơn vị quy đổi'] },
    deactivate: b, reactivate: b, delete: b, 'delete-blocked': b,
    error: { ...b, error: 'Đã xảy ra lỗi. Vui lòng thử lại.' },
  }[k];
}
/** Sheet đơn vị: khuôn _VLifecycleBottomSheetContent (đệm 20, câu xám, khe 24, hai nút). */
const lcSheet = (text, cancel, primary, danger) => `<div class="t2-lc"><p class="t2-sheettext">${esc(text)}</p>${gap(24)}<div class="t2-btnrow16">${button(cancel, { variant: 'secondary', full: true })}${button(primary, { full: true, tone: danger ? 'danger' : '' })}</div></div>`;
export const UNIT_SHEETS = {
  deactivate: ['Tắt đơn vị này?', () => lcSheet('Đơn vị "thùng" sẽ ẩn khỏi lựa chọn khi nhập/bán, dữ liệu cũ vẫn giữ nguyên.', 'Huỷ', 'Tắt', true)],
  reactivate: ['Bật lại đơn vị?', () => lcSheet('Đơn vị "két" sẽ được dùng lại trong nhập/bán hàng.', 'Huỷ', 'Bật', true)],
  delete: ['Xoá đơn vị quy đổi?', () => lcSheet('Đơn vị "thùng" sẽ bị xóa vĩnh viễn khỏi sản phẩm. Chỉ dùng khi đơn vị chưa có giao dịch hoặc khung giá. Nếu đã phát sinh dữ liệu, hệ thống sẽ gợi ý "Tắt đơn vị" thay vì xóa.', 'Huỷ', 'Xoá', true)],
  'delete-blocked': ['Không thể xóa đơn vị', () => lcSheet('Không thể xóa đơn vị này vì đã có dữ liệu phụ thuộc. Hãy dùng "Tắt đơn vị" để bảo toàn lịch sử.', 'Đóng', 'Tắt đơn vị', false)],
};

// ---------------------------------------------------------------- SP-11 giá cơ sở

/**
 * VPageScaffold("Giá cơ sở", subtitle, arrowBack). Chân nằm **trong thân** (Column[Expanded(cuộn), ProductFormBottomBar]) → không có gạch đôi như màn khác.
 * Có ĐVT: VCard(16)[ô "Giá cơ sở hiện tại" (viền textSecondary 20%, bo 8, đệm 16 / 12) | giá bold; khe 16; nhãn bodySmall "Giá cơ sở mới (đ / 1 hộp)";
 * khe 8; VMoneyField gợi ý "Ví dụ: 45,000", hậu tố "đ / hộp"; khe 8; câu nhỏ]. Chưa có ĐVT: khung viền đứt (borderDefault, 6 / 4, bo 8) + câu có chữ đậm.
 */
/**
 * SP-11 iPhone (chốt Impeccable Live 2026-12-03): một khối 3 dòng — "Giá hiện tại" (chỉ đọc, xám) · "Giá mới" (ô nhập viền xanh, đuôi "đ / <ĐVT>")
 * · "Thay đổi" (chênh lệch +/− đ và %, "Chưa đổi" khi bằng, "—" khi chưa có giá); câu ghi chú nhỏ bên dưới.
 */
function basePriceRows(s) {
  const num = Number(String(s.value || '').replace(/\D/g, '')) || null;
  let diff = '<b class="is-mut">—</b>';
  if (s.current != null && num != null) {
    const d = num - s.current;
    const pct = (Math.round((d / s.current) * 1000) / 10).toString().replace('.', ',');
    diff = d === 0 ? '<b class="is-mut">Chưa đổi</b>' : `<b class="${d > 0 ? 'is-up' : 'is-down'}">${d > 0 ? '+' : '−'}${esc(money(Math.abs(d)))} (${d > 0 ? '+' : '−'}${pct.replace('-', '')}%)</b>`;
  }
  const val = s.value ? `<b>${esc(s.value)}</b>` : '<b class="is-hint">Ví dụ: 45,000</b>';
  return `<div class="t2bm"><ul class="t2bm-rows"><li><span>Giá hiện tại</span><b class="is-ro">${s.current != null ? esc(money(s.current)) : '—'}</b></li><li><span>Giá mới</span><span class="t2bm-in">${val}<small>đ / ${esc(s.unit)}</small></span></li><li><span>Thay đổi</span>${diff}</li></ul><p class="t2bm-note">Giá cơ sở luôn gắn với đơn vị cơ sở của sản phẩm (${esc(s.unit)}).</p></div>`;
}

export function basePricePage(s, v) {
  const inner = s.unit
    ? basePriceRows(s)
    : `<div class="t2-dashed"><p class="t2-body1">Cần thiết lập <b>đơn vị cơ sở</b> cho sản phẩm trước khi nhập giá cơ sở.</p>${gap(8)}<p class="t2-small">Giá cơ sở luôn gắn với đơn vị cơ sở của sản phẩm.</p></div>`;
  const body = `<div class="t2-create"><div class="t2-subscroll">${inner}</div>${formBar({ enabled: !!s.unit && !!s.dirty, loading: s.saving, safe: true })}</div>`;
  return withToast(page(v, { title: 'Giá cơ sở', subtitle: PRODUCT, body }), v, s.toast);
}
export const basePriceState = (k) => ({
  default: { unit: 'hộp', current: 80000, value: '80.000' }, dirty: { unit: 'hộp', current: 80000, value: '85.000', dirty: true },
  empty: { unit: 'hộp', current: null, value: '' }, 'no-unit': { unit: null }, saving: { unit: 'hộp', current: 80000, value: '85.000', dirty: true, saving: true },
}[k]);

// ---------------------------------------------------------------- SP-12 khung giá

/**
 * VPageScaffold("Khung giá bán", subtitle, arrowBack). ListView đệm dọc 24: "ĐƠN VỊ & KHUNG GIÁ BÁN" caption bold (đệm 16 / 8), mỗi thẻ đệm 16 / 6:
 * ô (surface, viền borderDefault, bo 8, đệm 16): tên bold | chữ "Sửa" / "Thiết lập" màu success (InkWell, không vùng chạm 44); [ĐVT cơ sở: "Đơn vị cơ sở"]; khe 16;
 * 3 hàng "Giá cơ sở / Giá niêm yết / Giá sàn" (khe 8). Đơn vị tắt: nền background + "Đơn vị ngừng hoạt động" + VBadge "Không hoạt động".
 * Chưa có ĐVT: khung viền đứt + chân "Huỷ | Lưu thay đổi" (lưu luôn tắt). Lỗi: một dòng chữ giữa màn.
 */
export function priceBandsPage(s, v) {
  let body;
  if (s.loading) body = '<div class="t2-center"><span class="t2-spin t2-spin--material"></span></div>';
  else if (s.error) body = retryBody(s.error);
  else if (s.noUnit) {
    body = `<div class="t2-create"><div class="t2-subscroll"><div class="t2-dashed"><p class="t2-body1">Cần thiết lập <b>đơn vị cơ sở</b> cho sản phẩm trước khi thiết lập khung giá bán.</p>${gap(8)}<p class="t2-small">Khung giá bán được tính theo đơn vị cơ sở của sản phẩm.</p></div></div>${formBar({ enabled: false, safe: true })}</div>`;
  } else {
    const row = (l, p) => `<div class="t2-pricerow"><span>${esc(l)}</span><b>${p != null ? esc(money(p)) : '—'}</b></div>`;
    const cardOf = (r) => (r.active === false
      ? `<div class="t2-bandcard is-off"><span><b>${esc(r.unit)}</b><small>Đơn vị ngừng hoạt động</small></span>${badge('Không hoạt động', { tone: 'neutral', small: true })}</div>`
      : `<div class="t2-bandcard"><div class="t2-bandcard__head"><b>${esc(r.unit)}</b><span class="t2-bandlink">${r.list != null ? 'Sửa' : 'Thiết lập'}</span></div>${r.isBase ? `${gap(4)}<small>Đơn vị cơ sở</small>` : ''}${gap(16)}${row('Giá cơ sở', r.base)}${gap(8)}${row('Giá niêm yết', r.list)}${gap(8)}${row('Giá sàn', r.floor)}</div>`);
    // iPhone (chốt Impeccable Live 2026-12-03): nhóm theo đơn vị — tiêu đề tên (+ "· đơn vị cơ sở"); khối 3 dòng giá (thiếu → "Chưa có" vàng)
    // + dòng "Sửa khung giá ›" / "Thiết lập khung giá ›" xanh. Đơn vị tắt: tiêu đề + nhãn "Không hoạt động", khối xám một câu.
    const chev = `<i class="t2kb-chev">${icon('chevronRight')}</i>`;
    // T2-F4: khung đã cấu hình nhưng chưa có giá cơ sở → "Chờ giá cơ sở" (vàng), link "Sửa khung giá".
    const prow = (l, p, pending) => `<li class="t2kb-row"><span>${esc(l)}</span><b class="${p == null ? 'is-miss' : ''}">${p != null ? esc(money(p)) : pending ? 'Chờ giá cơ sở' : 'Chưa có'}</b></li>`;
    const group = (r) => (r.active === false
      ? `<section class="t2kb-sec"><h2>${esc(r.unit)} ${badge('Không hoạt động', { tone: 'neutral', small: true })}</h2><ul class="t2kb-list"><li class="is-off"><small>Đơn vị ngừng hoạt động — không bán được.</small></li></ul></section>`
      : `<section class="t2kb-sec"><h2>${esc(r.unit)}${r.isBase ? ' <small>· đơn vị cơ sở</small>' : ''}</h2><ul class="t2kb-list">${prow('Giá cơ sở', r.base)}${prow('Giá niêm yết', r.list, r.pending)}${prow('Giá sàn', r.floor, r.pending)}<li class="t2kb-link">${r.list != null || r.pending ? 'Sửa khung giá' : 'Thiết lập khung giá'}${chev}</li></ul></section>`);
    body = `<div class="t2-bandlist t2kb">${s.rows.map(group).join('')}</div>`;
  }
  return page(v, { title: 'Khung giá bán', subtitle: PRODUCT, body });
}
export const priceBandsState = (k) => ({
  default: { rows: [{ unit: 'hộp', isBase: true, base: 80000, list: 125000, floor: 110000 }, { unit: 'thùng', base: 1600000, list: null, floor: null }, { unit: 'két', active: false }] },
  loading: { loading: true }, 'no-unit': { noUnit: true }, error: { error: 'Đã xảy ra lỗi. Vui lòng thử lại.' },
  pending: { rows: [{ unit: 'hộp', isBase: true, base: null, list: null, floor: null, pending: true }, { unit: 'thùng', base: null, list: null, floor: null }] },
}[k]);

// ---------------------------------------------------------------- SP-13 sửa khung giá một đơn vị

/**
 * VPageScaffold("Khung giá bán", subtitle — cùng tiêu đề với SP-12). Thân đệm 16: ô "Giá cơ sở / 1 hộp" | giá H4 bold; khe 16; ô (bo 8) VChoiceList "Cách tính"
 * 3 lựa chọn có mô tả; khe 16; ô chi tiết theo cách tính. Chữ trong các section dùng Text() không màu (màu chữ mặc định).
 */
/** Các phần của màn sửa khung giá (dùng chung trang iPhone và hộp thoại web): { base, choices, choiceList, detail }. */
export function editBandParts(s) {
  const base = 80000;
  const choices = [['storeRule', 'Theo khung giá cửa hàng', 'Tự động áp dụng khung giá cửa hàng.'], ['customConfig', 'Tự động riêng theo cấu hình', 'Tự động tính giá theo cấu hình của sản phẩm.'], ['manual', 'Nhập thủ công', 'Tự nhập giá cho đơn vị này.']];
  const choiceList = `<span class="t2-label">Cách tính</span>${choices.map(([k, l, h]) => `<div class="t2-choice2"><span class="t2-radio${s.type === k ? ' is-on' : ''}"></span><span><b>${esc(l)}</b><small>${esc(h)}</small></span></div>`).join('')}`;
  const prow = (l, p, bold = true) => `<div class="t2-pricerow t2-pricerow--plain"><span>${esc(l)}</span>${bold ? `<b>${p == null ? '—' : esc(money(p))}</b>` : `<span>${esc(p)}</span>`}</div>`;
  let detail;
  if (s.type === 'storeRule' && s.unavailable) {
    // T2-F4: không áp được khung cửa hàng (chưa có giá cơ sở / chưa cấu hình) → câu lý do, "Lưu thay đổi" mờ.
    detail = `<p class="t2-small">Khung của cửa hàng đang áp dụng</p>${gap(12)}<p class="t2-body1">${esc(s.unavailable)}</p>`;
  } else if (s.type === 'storeRule') {
    detail = `<p class="t2-small">Khung của cửa hàng đang áp dụng</p>${gap(16)}${prow('Giá niêm yết', ratioText(102400, base), false)}${gap(12)}${prow('Giá sàn', ratioText(91200, base), false)}${gap(16)}<hr class="t2-divider">${gap(16)}${prow('Giá niêm yết', 102400)}${gap(12)}${prow('Giá sàn', 91200)}`;
  } else if (s.type === 'customConfig') {
    const ratio = (l, val, p) => `<span class="t2-plainlabel">${esc(l)}</span>${gap(8)}<div class="t2-ratiorow"><span class="t2-w120">${input({ value: val, suffix: suffixText('%') })}</span><span>${p == null ? '= —' : `= ${esc(money(p))}`}</span></div>`;
    detail = `<p class="t2-small">Nhập cấu hình tính toán</p>${gap(16)}${ratio('Tỷ lệ giá niêm yết', '35', 108000)}${gap(16)}${ratio('Tỷ lệ giá sàn', '15', 92000)}${gap(16)}<hr class="t2-divider">${gap(16)}${prow('Giá niêm yết (dự kiến)', 108000)}${gap(12)}${prow('Giá sàn (dự kiến)', 92000)}${gap(16)}<div class="t2-notebox">Giá sẽ tự cập nhật khi Giá cơ sở thay đổi.</div>`;
  } else {
    const mrow = (l, val, err) => `<div class="t2-moneyrow"><span>${esc(l)}</span><span>${field({ control: input({ value: val, suffix: suffixText('đ'), invalid: !!err }), error: err })}</span></div>`;
    detail = `<p class="t2-small">Nhập giá thủ công</p>${gap(16)}${mrow('Giá niêm yết', '125.000')}${gap(16)}${mrow('Giá sàn', s.floorError ? '130.000' : '110.000', s.floorError)}${gap(16)}<div class="t2-notebox">Giá sẽ không tự cập nhật khi Giá cơ sở thay đổi.</div>`;
  }
  return { base, choices, choiceList, detail };
}

/**
 * SP-13 iPhone (chốt Impeccable Live 2026-12-03, cùng kiểu bước giá khi tạo SP): dòng "Giá cơ sở / 1 hộp"; "Cách tính" là nút phân đoạn
 * "Giá cửa hàng | Tự động riêng | Thủ công" + câu mô tả; dưới là khối dòng theo cách tính — cửa hàng: "Giá áp dụng" (giá + "+n% so với giá cơ sở");
 * tự động riêng: hai ô % rồi "Giá dự kiến"; thủ công: dòng nhãn | ô tiền. Ghi chú tự cập nhật / không tự cập nhật ở cuối.
 */
function editBandMobile(s) {
  const base = 80000;
  const segs = [['storeRule', 'Giá cửa hàng', 'Tự động áp dụng khung giá cửa hàng.'], ['customConfig', 'Tự động riêng', 'Tự động tính giá theo cấu hình của sản phẩm.'], ['manual', 'Thủ công', 'Tự nhập giá cho đơn vị này.']];
  const seg = `<div class="t2ek-seg" role="radiogroup">${segs.map(([k, l]) => `<button type="button" class="${s.type === k ? 'is-on' : ''}" role="radio" aria-checked="${s.type === k}">${esc(l)}</button>`).join('')}</div><p class="t2ek-desc">${esc(segs.find(([k]) => k === s.type)[2])}</p>`;
  const pct = (p) => Math.round((p / base - 1) * 100);
  const res = (title, list, floor) => `<p class="t2ek-h">${esc(title)}</p><ul class="t2ek-list">${[['Giá niêm yết', list], ['Giá sàn', floor]].map(([l, p]) => `<li><span><b>${l}</b><small>+${pct(p)}% so với giá cơ sở</small></span><strong>${esc(money(p))}</strong></li>`).join('')}</ul>`;
  const note = (t) => `<p class="t2ek-note">${icon('info')}<span>${esc(t)}</span></p>`;
  let detail;
  if (s.type === 'storeRule' && s.unavailable) detail = `<p class="t2ek-h">Giá áp dụng</p><div class="t2ek-warn">${icon('info')}<span>${esc(s.unavailable)}</span></div>`;
  else if (s.type === 'storeRule') detail = res('Giá áp dụng', 102400, 91200);
  else if (s.type === 'customConfig') {
    const ratio = (l, val) => `<span class="t2-colfield"><span class="t2ek-lab">${esc(l)}</span>${input({ value: val, suffix: suffixText('%') })}</span>`;
    detail = `<p class="t2ek-h">Tỷ lệ so với giá cơ sở</p><div class="t2-row2">${ratio('Giá niêm yết', '35')}${ratio('Giá sàn', '15')}</div>${res('Giá dự kiến', 108000, 92000)}${note('Giá sẽ tự cập nhật khi Giá cơ sở thay đổi.')}`;
  } else {
    const mrow = (l, val, err) => `<li class="t2ek-in"><b>${esc(l)}</b><span>${input({ value: val, suffix: suffixText('đ'), invalid: !!err })}</span></li>${err ? `<li class="t2ek-err">${esc(err)}</li>` : ''}`;
    detail = `<p class="t2ek-h">Giá nhập</p><ul class="t2ek-list">${mrow('Giá niêm yết', '125.000')}${mrow('Giá sàn', s.floorError ? '130.000' : '110.000', s.floorError)}</ul>${note('Giá sẽ không tự cập nhật khi Giá cơ sở thay đổi.')}`;
  }
  return `<div class="t2ek"><div class="t2ek-base"><span>Giá cơ sở <small>/ 1 hộp</small></span><b>${esc(money(base))}</b></div><p class="t2ek-h">Cách tính</p>${seg}${detail}</div>`;
}

export function editBandPage(s, v) {
  const body = `<div class="t2-subscroll">${editBandMobile(s)}</div>`;
  return withToast(page(v, { title: 'Khung giá bán', subtitle: PRODUCT, body, bottomBar: formBar({ enabled: !!s.dirty && !s.saveOff }) }), v, s.toast);
}
export const editBandState = (k) => ({
  store: { type: 'storeRule' }, custom: { type: 'customConfig', dirty: true }, manual: { type: 'manual', dirty: true }, overwrite: { type: 'storeRule', dirty: true },
  // T2-F4 (2026-12-07): sàn > niêm yết → câu dưới ô sàn, "Lưu thay đổi" mờ; cửa hàng không áp được → câu lý do.
  'floor-error': { type: 'manual', dirty: true, floorError: 'Giá sàn không được lớn hơn giá niêm yết.', saveOff: true },
  'store-unavailable': { type: 'storeRule', dirty: true, unavailable: 'Cần có Giá cơ sở trước khi áp dụng khung giá cửa hàng.', saveOff: true },
}[k]);

/** price_band_overwrite_dialog (showVAdaptiveSheet không tiêu đề): tiêu đề tự vẽ trong nội dung, câu, ô surfaceAlt "Niêm yết hiện tại / Sàn hiện tại", "Hủy" | "Ghi đè". */
export const overwriteSheet = () => `<div class="t2-lc"><h3 class="t2-h3">Ghi đè khung giá hiện tại?</h3>${gap(12)}<p class="t2-sheettext">Sản phẩm đã có khung giá bán. Áp dụng quy tắc cửa hàng sẽ thay thế giá hiện tại.</p>${gap(16)}<div class="t2-curbox"><span>Niêm yết hiện tại: ${esc(money(125000))}</span>${gap(4)}<span>Sàn hiện tại: ${esc(money(110000))}</span></div>${gap(24)}<div class="t2-btnrow16">${button('Hủy', { variant: 'secondary', full: true })}${button('Ghi đè', { full: true })}</div></div>`;
```

### Ghép trong `app/main.js:197-242` (sau Q29)

```js
  else if ((v.screen === 'units' || v.screen === 'units-sheet') && v.width >= WIDE) {
    // Web (chốt Live 2026-12-01): hộp thoại 600 trên khu Sản phẩm, danh sách gọn có menu ⋮ (pcc-web.js unitsBody); sheet xác nhận chồng lên trên.
    const s = unitsState(v.screen === 'units' ? v.state : 'default');
    const p = PCC.sp1;
    ({ page } = productArea(v, { ...listState('loaded'), selectedId: p.id }, { webDetail: (t) => pccPane({ p }, t), detail: () => '' }));
    const t = s.toast ? toast(s.toast[0], '', s.toast[1], { bottom: 24, left: v.width - 460, width: 460 }) : '';
    if (s.error) { // T2-F4: lỗi tải đơn vị → câu + "Thử lại", không chân
      overlay = formDialog({ title: 'Đơn vị đo lường', name: p.name, groups: [retryBody(s.error)], noFoot: true, cls: 't2fd--600' });
      return renderShell({ device: v.device, width: v.width, height: v.height, location: `/products/items/${p.id}`, orgName: 'Mosaic Retail Demo', overlay }, page);
    }
    const en = unitsSaveEnabled({ persisted: s.persisted, editingBase: s.editBase, input: s.baseInput || '', base: s.base || '', adding: s.adding, convName: s.convName || '' });
    const conf = v.screen === 'units-sheet' ? sheet(UNIT_SHEETS[v.state][1](), { title: UNIT_SHEETS[v.state][0] }) : '';
    overlay = `${formDialog({ title: 'Đơn vị đo lường', name: p.name, groups: [unitsBody(s)], enabled: !!en, cls: 't2fd--600 t2fd--units' })}${t}${conf}`;
    return renderShell({ device: v.device, width: v.width, height: v.height, location: `/products/items/${p.id}`, orgName: 'Mosaic Retail Demo', overlay }, page);
  } else if (v.screen === 'units') page = unitsPage(unitsState(v.state), v);
  else if (v.screen === 'units-sheet') {
    page = unitsPage(unitsState('default'), v);
    const [title, make] = UNIT_SHEETS[v.state];
    overlay = sheet(make(), { title });
  } else if (v.screen === 'base-price' && v.width >= WIDE) {
    // Web (chốt Live 2026-12-01): hộp thoại 600 trên khu Sản phẩm, so sánh "hiện tại → mới" (pcc-web.js basePriceBody).
    const s = basePriceState(v.state);
    const p = PCC.sp1;
    ({ page } = productArea(v, { ...listState('loaded'), selectedId: p.id }, { webDetail: (t) => pccPane({ p }, t), detail: () => '' }));
    const t = s.toast ? toast(s.toast[0], '', s.toast[1], { bottom: 24, left: v.width - 460, width: 460 }) : '';
    overlay = `${formDialog({ title: 'Giá cơ sở', name: p.name, groups: [basePriceBody(s)], enabled: !!(s.unit && s.dirty), loading: !!s.saving, cls: 't2fd--600' })}${t}`;
    return renderShell({ device: v.device, width: v.width, height: v.height, location: `/products/items/${p.id}`, orgName: 'Mosaic Retail Demo', overlay }, page);
  } else if (v.screen === 'base-price') page = basePricePage(basePriceState(v.state), v);
  else if (v.screen === 'price-bands' && v.width >= WIDE) {
    // Web (chốt Live 2026-12-01): hộp thoại bảng 760 trên khu Sản phẩm, chỉ xem (pcc-web.js priceBandsBody); đóng bằng ✕.
    const p = PCC.sp1;
    ({ page } = productArea(v, { ...listState('loaded'), selectedId: p.id }, { webDetail: (t) => pccPane({ p }, t), detail: () => '' }));
    overlay = formDialog({ title: 'Khung giá bán', name: p.name, groups: [priceBandsBody(priceBandsState(v.state))], noFoot: true, cls: 't2fd--760' });
    return renderShell({ device: v.device, width: v.width, height: v.height, location: `/products/items/${p.id}`, orgName: 'Mosaic Retail Demo', overlay }, page);
  } else if (v.screen === 'price-bands') page = priceBandsPage(priceBandsState(v.state), v);
  else if (v.screen === 'edit-band' && v.width >= WIDE) {
    // Web (chốt Live 2026-12-01): hộp thoại 680 trên khu Sản phẩm, "Cách tính" là nút phân đoạn; hộp "Ghi đè" chồng lên trên.
    const s = editBandState(v.state);
    const p = PCC.sp1;
    ({ page } = productArea(v, { ...listState('loaded'), selectedId: p.id }, { webDetail: (t) => pccPane({ p }, t), detail: () => '' }));
    const ow = v.state === 'overwrite' ? sheet(overwriteSheet(), { label: 'Ghi đè khung giá' }) : '';
    overlay = `${formDialog({ title: 'Khung giá bán', name: `${p.name} · ${p.unit}`, groups: [editBandBody(editBandParts(s), s.type, p.unit)], enabled: !!s.dirty && !s.saveOff, cls: 't2fd--680' })}${ow}`;
    return renderShell({ device: v.device, width: v.width, height: v.height, location: `/products/items/${p.id}`, orgName: 'Mosaic Retail Demo', overlay }, page);
  } else if (v.screen === 'edit-band') {
    page = editBandPage(editBandState(v.state), v);
    if (v.state === 'overwrite') overlay = sheet(overwriteSheet(), { label: 'Ghi đè khung giá' });
```

### CSS (`styles/t2.css`, số dòng ở comment)

```css
/* 24-29 */
.t2-center { flex: 1; display: grid; place-items: center; }
.t2-h4 { margin: 0; font-size: var(--sh-fs-md); line-height: 20px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t2-body2 { margin: 0; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t2-small { margin: 0; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t2-small--danger { color: var(--c45-v2-text-danger); }
.t2-divider { flex: 0 0 auto; margin: 0; border: 0; border-top: 1px solid var(--c45-v2-border-default); }
/* 77-80 */
.t2-label { margin-bottom: 8px; font-size: var(--sh-fs-md); line-height: 20px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t2-label i { font-style: normal; color: var(--c45-v2-text-danger); }
.t2-label--small { display: block; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 700; } /* _LabeledSearchDropdown: bodySmall w700 */
.t2-error { margin-top: 8px; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-danger); }
/* 224-224 */
.t2-input__suffix { flex: 0 0 auto; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 500; color: var(--c45-v2-text-secondary); }
/* 283-283 */
.t2-skipbtn { min-height: 40px; padding: 0 12px; border: 0; border-radius: 20px; background: transparent; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 500; color: var(--c45-v2-text-secondary); cursor: pointer; }
/* 315-315 */
.t2-colfield { display: flex; flex-direction: column; min-width: 0; }
/* 353-353 */
.t2-centertext { margin: 0; padding: 0 var(--c45-v2-space-4); text-align: center; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 500; color: var(--c45-v2-text-secondary); }
/* 384-385 */
.t2-lc { display: flex; flex-direction: column; padding: 20px; }
.t2-sheettext { margin: 0; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 500; color: var(--c45-v2-text-secondary); }
/* 424-432 */
.t2-small--warn { color: var(--c45-v2-text-warning); }
.t2-body1 { margin: 0; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 500; color: var(--c45-v2-text-primary); }
.t2-body1 b { font-weight: 700; }
.t2-caps { margin: 0; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 700; color: var(--c45-v2-text-secondary); }
.t2-caps--pad { padding: 8px 16px; font-size: var(--sh-fs-xs); line-height: 18px; }
.t2-unitbase { font-size: var(--sh-fs-md); line-height: 20px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t2-addline { display: flex; align-items: center; justify-content: center; gap: 8px; width: 100%; padding: 12px 0; border: 1px solid rgb(47 122 58 / .5); border-radius: var(--c45-v2-radius-input); background: transparent; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 500; color: var(--c45-v2-action-primary-default); cursor: pointer; }
.t2-addline .icon { font-size: 18px; }
.t2-inlinesave { display: flex; align-items: center; justify-content: flex-end; gap: 8px; }
/* 451-451 */
.t2-dashed { padding: 16px; border: 1px dashed var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-input); }
/* 461-464 */
.t2-pricerow { display: flex; align-items: center; justify-content: space-between; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t2-pricerow b { font-weight: 500; color: var(--c45-v2-text-primary); }
.t2-pricerow--plain { color: var(--c45-v2-text-primary); }
.t2-pricerow--plain b { font-weight: 700; }
/* 477-486 */
.t2-plainlabel { font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-primary); }
.t2-ratiorow { display: flex; align-items: center; gap: 12px; font-size: var(--sh-fs-md); line-height: 22px; color: var(--c45-v2-text-primary); }
.t2-w120 { flex: 0 0 120px; width: 120px; }
.t2-notebox { padding: 12px; border: 1px solid var(--c45-v2-border-default); border-radius: 4px; background: var(--c45-v2-surface-canvas); font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-primary); }
.t2-moneyrow { display: flex; align-items: center; gap: 16px; font-size: var(--sh-fs-md); line-height: 22px; color: var(--c45-v2-text-primary); }
.t2-moneyrow > span:first-child { flex: 2 1 0; }
.t2-moneyrow > span:last-child { flex: 3 1 0; min-width: 0; }
.t2-moneyrow input { text-align: right; }
.t2-h3 { margin: 0; font-size: var(--sh-fs-h3); line-height: 26px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t2-curbox { display: flex; flex-direction: column; padding: 12px; border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-input); background: var(--c45-v2-surface-canvas); font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-primary); }
/* 890-961 */
/* SP-09 đơn vị web (formDialog, chốt Live 2026-11-30) */
.t2fd--600 { max-width: 600px; }
/* SP-09 đơn vị web — danh sách gọn + menu ⋮ (pcc-web.js unitsBody, chốt Live 2026-12-01) */
.t2fd--units .t2fd-body { overflow: visible; }
.t2un { display: flex; flex-direction: column; gap: 20px; }
.t2un h3 { margin: 0 0 8px; font-size: var(--sh-fs-xs); line-height: 18px; font-weight: 700; color: var(--c45-v2-text-secondary); }
.t2un-base h3 { display: inline-block; margin: 0 12px 0 0; }
.t2un-chip { display: inline-block; padding: 4px 14px; border: 1px solid var(--c45-v2-border-brand); border-radius: 999px; background: var(--c45-v2-surface-brand); font-size: var(--sh-fs-md); line-height: 22px; font-weight: 700; color: var(--c45-v2-text-brand); }
.t2un-note { margin: 8px 0 0; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t2un-base .t2-small, .t2un-base .t2-body1 { margin-top: 8px; }
.t2un-list { border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-card); }
.t2un-row { position: relative; display: flex; align-items: center; gap: 12px; min-height: 56px; padding: 0 8px 0 12px; }
.t2un-row + .t2un-row { border-top: 1px solid var(--c45-v2-border-default); }
.t2un-ic { display: grid; place-items: center; flex: 0 0 32px; width: 32px; height: 32px; border-radius: var(--c45-v2-radius-input); background: var(--c45-v2-surface-canvas); color: var(--c45-v2-text-secondary); font-size: 18px; }
.t2un-name { flex: 1; display: flex; align-items: center; gap: 8px; min-width: 0; }
.t2un-name b { font-size: var(--sh-fs-md); line-height: 22px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t2un-name i { padding: 1px 8px; border-radius: 999px; background: var(--c45-v2-neutral-150); font-style: normal; font-size: var(--sh-fs-xs); line-height: 18px; font-weight: 600; color: var(--c45-v2-text-secondary); }
.t2un-rate { font-size: var(--sh-fs-md); line-height: 22px; font-weight: 600; color: var(--c45-v2-text-primary); font-variant-numeric: tabular-nums; }
.t2un-row.is-off .t2un-name b, .t2un-row.is-off .t2un-rate { color: var(--c45-v2-text-secondary); }
.t2un-more { display: grid; place-items: center; width: 36px; height: 36px; padding: 0; border: 0; border-radius: var(--c45-v2-radius-button); background: transparent; color: var(--c45-v2-text-secondary); font: inherit; font-size: 18px; cursor: pointer; }
.t2un-more:hover, .t2un-more.is-on { background: var(--c45-v2-neutral-150); color: var(--c45-v2-text-primary); }
.t2un-more:focus-visible, .t2un-menu button:focus-visible { outline: 2px solid var(--c45-v2-focus-ring); outline-offset: 2px; }
.t2un-menu { position: absolute; z-index: 5; top: 46px; right: 8px; display: flex; flex-direction: column; min-width: 180px; padding: 6px; border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-card); background: var(--c45-v2-surface-default); box-shadow: 0 8px 24px rgba(14, 17, 22, 0.12); }
.t2un-menu button { height: 40px; padding: 0 12px; border: 0; border-radius: var(--c45-v2-radius-button); background: transparent; font: inherit; font-size: var(--sh-fs-md); font-weight: 500; text-align: left; color: var(--c45-v2-text-primary); cursor: pointer; }
.t2un-menu button:hover { background: var(--c45-v2-neutral-50); }
.t2un-menu .is-danger { color: var(--c45-v2-text-danger); }
.t2un-menu .is-danger:hover { background: var(--c45-v2-surface-danger); }
/* SP-11 giá cơ sở web (pcc-web.js basePriceBody, chốt Live 2026-12-01): so sánh hiện tại → mới */
.t2bp { display: grid; grid-template-columns: 1fr 24px 1fr; gap: 12px; align-items: end; }
.t2bp-lbl { margin: 0 0 8px; font-size: var(--sh-fs-md); line-height: 20px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t2bp-ro { display: flex; align-items: center; height: 44px; padding: 0 12px; border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-input); background: var(--c45-v2-neutral-50); font-size: var(--sh-fs-md); font-weight: 600; color: var(--c45-v2-text-secondary); font-variant-numeric: tabular-nums; }
.t2bp-arrow { display: grid; place-items: center; height: 44px; color: var(--c45-v2-text-muted); font-size: 18px; }
.t2bp-note { margin-top: 8px; }
/* SP-12 khung giá bán web (pcc-web.js priceBandsBody, chốt Live 2026-12-01): bảng chỉ xem */
.t2fd--760 { max-width: 760px; }
.t2pb-caps { margin-bottom: 12px; }
.t2pb-err { margin: 24px 0; text-align: center; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 500; color: var(--c45-v2-text-primary); }
.t2pb-table { border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-card); overflow: hidden; }
.t2pb-tr { display: grid; grid-template-columns: minmax(0, 1.4fr) repeat(3, minmax(0, 1fr)) 96px; column-gap: 12px; align-items: center; min-height: 56px; padding: 8px 12px 8px 16px; }
.t2pb-tr + .t2pb-tr { border-top: 1px solid var(--c45-v2-border-default); }
.t2pb-tr--head { min-height: 40px; background: var(--c45-v2-neutral-50); }
.t2pb-tr--head span { font-size: var(--sh-fs-xs); line-height: 18px; font-weight: 600; color: var(--c45-v2-text-secondary); }
.t2pb-tr > span { font-size: var(--sh-fs-md); line-height: 22px; font-weight: 500; color: var(--c45-v2-text-primary); font-variant-numeric: tabular-nums; }
.t2pb-tr .is-num { text-align: right; }
.t2pb-tr b { font-weight: 700; }
.t2pb-unit { display: flex; flex-direction: column; }
.t2pb-unit b { font-size: var(--sh-fs-md); line-height: 22px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t2pb-unit small { font-size: var(--sh-fs-xs); line-height: 18px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t2pb-none { font-style: normal; color: var(--c45-v2-text-muted); }
.t2pb-tr.is-off { background: var(--c45-v2-neutral-50); }
.t2pb-tr.is-off .t2pb-unit b { color: var(--c45-v2-text-secondary); }
.t2pb-offcell { grid-column: 2 / -1; display: flex; justify-content: flex-end; }
.t2pb-act { justify-self: end; height: 32px; padding: 0 12px; border: 1px solid var(--c45-v2-border-strong); border-radius: var(--c45-v2-radius-button); background: var(--c45-v2-surface-default); font: inherit; font-size: var(--sh-fs-sm); font-weight: 600; color: var(--c45-v2-text-primary); cursor: pointer; }
.t2pb-act:hover { background: var(--c45-v2-neutral-50); }
.t2pb-act:focus-visible { outline: 2px solid var(--c45-v2-focus-ring); outline-offset: 2px; }
.t2pb-act.is-setup { border-color: var(--c45-v2-border-brand); background: var(--c45-v2-surface-brand); color: var(--c45-v2-text-brand); }
.t2pb-tr.is-off .t2-badge { background: var(--c45-v2-surface-default); box-shadow: inset 0 0 0 1px var(--c45-v2-border-default); color: var(--c45-v2-text-secondary); }
/* SP-13 sửa khung giá web (pcc-web.js editBandBody, chốt Live 2026-12-01): nút phân đoạn "Cách tính" */
.t2fd--680 { max-width: 680px; }
.t2eb-base { display: flex; align-items: center; justify-content: space-between; padding: 12px 16px; border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-input); background: var(--c45-v2-neutral-50); }
.t2eb-base span { display: flex; flex-direction: column; }
.t2eb-base b { font-size: var(--sh-fs-md); line-height: 22px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t2eb-base small { font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t2eb-base strong { font-size: var(--sh-fs-lg); line-height: 24px; font-weight: 700; color: var(--c45-v2-text-primary); font-variant-numeric: tabular-nums; }
.t2eb-lbl { display: block; margin-top: 16px; }
.t2eb-seg { display: flex; margin-top: 8px; padding: 3px; gap: 2px; border: 1px solid var(--c45-v2-border-strong); border-radius: var(--c45-v2-radius-input); background: var(--c45-v2-neutral-50); }
.t2eb-seg__o { flex: 1; height: 36px; padding: 0 8px; border: 0; border-radius: 6px; background: transparent; font: inherit; font-size: var(--sh-fs-sm); font-weight: 600; color: var(--c45-v2-text-secondary); cursor: pointer; white-space: nowrap; }
.t2eb-seg__o:hover { color: var(--c45-v2-text-primary); }
.t2eb-seg__o:focus-visible { outline: 2px solid var(--c45-v2-focus-ring); outline-offset: 2px; }
.t2eb-seg__o.is-on { background: var(--c45-v2-surface-default); color: var(--c45-v2-text-brand); box-shadow: 0 1px 2px rgba(14,17,22,.08), 0 0 0 1px var(--c45-v2-border-default); }
.t2eb-desc { margin: 8px 0 0; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t2eb-box { margin-top: 16px; padding: 16px; border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-input); background: var(--c45-v2-surface-default); }
/* 1313-1387 */
/* SP-09 đơn vị iPhone (chốt Live 2026-12-03: danh sách gọn + ⋮) */
.t2um .t2um-sec + .t2um-sec { margin-top: 20px; }
.t2um .t2um-sec h2 { margin: 0 4px 8px; font-size: var(--sh-fs-sm); font-weight: 700; color: var(--c45-v2-text-secondary); }
.t2um .t2um-base { display: flex; flex-direction: column; gap: 4px; padding: 14px var(--c45-v2-space-4); border: 1px solid var(--c45-v2-border-brand); border-radius: var(--c45-v2-radius-card); background: var(--c45-v2-surface-brand); }
.t2um .t2um-base b { font-size: var(--sh-fs-h3); font-weight: 700; color: var(--c45-v2-text-brand); }
.t2um .t2um-base small { font-size: var(--sh-fs-xs); color: var(--c45-v2-text-secondary); }
.t2um .t2um-card { display: flex; flex-direction: column; padding: var(--c45-v2-space-4); border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-card); background: var(--c45-v2-surface-default); }
.t2um .t2um-list { margin: 0; padding: 0; list-style: none; border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-card); background: var(--c45-v2-surface-default); }
.t2um .t2um-list > li { position: relative; display: flex; align-items: center; gap: 10px; min-height: 52px; padding: 4px 4px 4px var(--c45-v2-space-4); }
.t2um .t2um-list > li + li { border-top: 1px solid var(--c45-v2-border-default); }
.t2um .t2um-n { flex: 1; display: flex; align-items: center; gap: 8px; font-size: 15px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t2um .t2um-r { font-size: var(--sh-fs-md); color: var(--c45-v2-text-secondary); font-variant-numeric: tabular-nums; }
.t2um .t2um-more { display: grid; place-items: center; width: 44px; height: 44px; border: 0; border-radius: var(--c45-v2-radius-pill); background: none; font-size: 20px; color: var(--c45-v2-text-secondary); cursor: pointer; }
.t2um li.is-open .t2um-more { background: var(--c45-v2-neutral-150); }
.t2um li.is-off .t2um-n, .t2um li.is-off .t2um-r { opacity: 0.55; }
.t2um .t2um-menu { position: absolute; top: calc(100% - 4px); right: 8px; z-index: 6; display: flex; flex-direction: column; min-width: 180px; padding: 4px 0; border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-input); background: var(--c45-v2-surface-default); box-shadow: var(--c45-v2-elevation-e3); }
.t2um .t2um-menu button { display: flex; align-items: center; gap: 10px; height: 44px; padding: 0 14px; border: 0; background: none; font: inherit; font-size: var(--sh-fs-md); font-weight: 500; color: var(--c45-v2-text-primary); text-align: left; cursor: pointer; }
.t2um .t2um-menu button svg { font-size: 18px; color: var(--c45-v2-text-secondary); }
.t2um .t2um-menu button.is-danger, .t2um .t2um-menu button.is-danger svg { color: var(--c45-v2-text-danger); }
.t2um .t2um-empty { font-size: var(--sh-fs-md); color: var(--c45-v2-text-secondary); }
.t2um .t2um-add { gap: 8px !important; padding-left: 14px !important; font-size: var(--sh-fs-md); font-weight: 600; color: var(--c45-v2-text-brand); cursor: pointer; }
.t2um .t2um-add svg { font-size: 20px; }
.t2um .t2um-form { display: block !important; padding: var(--c45-v2-space-4) !important; }
/* SP-11 giá cơ sở iPhone (chốt Live 2026-12-03: khối 3 dòng) */
.t2bm { display: flex; flex-direction: column; }
.t2bm-rows { margin: 0; padding: 0; list-style: none; border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-card); background: var(--c45-v2-surface-default); }
.t2bm-rows li { display: flex; align-items: center; justify-content: space-between; gap: 12px; min-height: 52px; padding: 6px var(--c45-v2-space-4); font-size: var(--sh-fs-md); color: var(--c45-v2-text-secondary); }
.t2bm-rows li + li { border-top: 1px solid var(--c45-v2-border-default); }
.t2bm-rows b { font-weight: 600; color: var(--c45-v2-text-primary); font-variant-numeric: tabular-nums; }
.t2bm-rows b.is-ro { color: var(--c45-v2-text-secondary); }
.t2bm-rows b.is-mut { font-weight: 500; color: var(--c45-v2-text-muted); }
.t2bm-rows b.is-up { color: var(--c45-v2-text-success); }
.t2bm-rows b.is-down { color: var(--c45-v2-text-danger); }
.t2bm-in { display: flex; align-items: baseline; justify-content: flex-end; gap: 6px; min-width: 150px; padding: 8px 12px; border: 1px solid var(--c45-v2-action-primary-default); border-radius: var(--c45-v2-radius-input); box-shadow: 0 0 0 3px var(--c45-v2-surface-brand); }
.t2bm-in b { font-size: 17px; }
.t2bm-in b.is-hint { font-weight: 400; color: var(--c45-v2-text-muted); }
.t2bm-in small { font-size: var(--sh-fs-xs); color: var(--c45-v2-text-secondary); }
.t2bm-note { margin: 12px 4px 0; font-size: var(--sh-fs-xs); line-height: 17px; color: var(--c45-v2-text-muted); }
/* SP-12 khung giá iPhone (chốt Live 2026-12-03: nhóm theo đơn vị) */
.t2kb.t2-bandlist { display: flex; flex-direction: column; padding: var(--c45-v2-space-4) var(--c45-v2-space-4) 32px; }
.t2kb-sec + .t2kb-sec { margin-top: 18px; }
.t2kb-sec h2 { display: flex; align-items: center; gap: 8px; margin: 0 4px 8px; font-size: 15px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t2kb small { font-size: var(--sh-fs-xs); font-weight: 400; color: var(--c45-v2-text-secondary); }
.t2kb-list { margin: 0; padding: 0; list-style: none; overflow: hidden; border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-card); background: var(--c45-v2-surface-default); }
.t2kb-list > li { display: flex; align-items: center; justify-content: space-between; gap: 10px; min-height: 46px; padding: 8px 16px; }
.t2kb-list > li + li { border-top: 1px solid var(--c45-v2-border-default); }
.t2kb-list > li.is-off { min-height: 52px; background: var(--c45-v2-neutral-50); }
.t2kb-row { font-size: var(--sh-fs-md); color: var(--c45-v2-text-secondary); }
.t2kb-row b { font-weight: 600; color: var(--c45-v2-text-primary); font-variant-numeric: tabular-nums; }
.t2kb-row b.is-miss { font-weight: 500; color: var(--c45-v2-text-warning); }
.t2kb-list > li.t2kb-link { padding-right: 8px; font-size: var(--sh-fs-md); font-weight: 600; color: var(--c45-v2-text-brand); cursor: pointer; }
.t2kb-chev { display: grid; font-size: 18px; color: var(--c45-v2-text-muted); }
.t2kb-sec h2 .t2-badge { align-self: center; background: var(--c45-v2-neutral-150); color: var(--c45-v2-text-secondary); }
/* SP-13 sửa khung giá iPhone (chốt Live 2026-12-03: phân đoạn + khối dòng) */
.t2ek { display: flex; flex-direction: column; }
.t2ek small { display: block; font-size: var(--sh-fs-xs); font-weight: 400; line-height: 17px; color: var(--c45-v2-text-secondary); }
.t2ek-h { margin: 20px 4px 8px; font-size: var(--sh-fs-sm); font-weight: 700; color: var(--c45-v2-text-secondary); }
.t2ek-base { display: flex; align-items: center; justify-content: space-between; min-height: 52px; padding: 6px var(--c45-v2-space-4); border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-card); background: var(--c45-v2-surface-default); font-size: var(--sh-fs-md); color: var(--c45-v2-text-secondary); }
.t2ek-base small { display: inline; }
.t2ek-base b { font-size: 16px; font-weight: 700; color: var(--c45-v2-text-primary); font-variant-numeric: tabular-nums; }
.t2ek-seg { display: grid; grid-template-columns: repeat(3, 1fr); gap: 2px; padding: 3px; border-radius: 10px; background: var(--c45-v2-neutral-150); }
.t2ek-seg button { height: 36px; border: 0; border-radius: var(--c45-v2-radius-input); background: none; font: inherit; font-size: var(--sh-fs-sm); font-weight: 600; color: var(--c45-v2-text-secondary); cursor: pointer; }
.t2ek-seg button.is-on { background: var(--c45-v2-surface-default); color: var(--c45-v2-text-primary); box-shadow: 0 1px 2px rgba(0, 0, 0, 0.08); }
.t2ek-desc { margin: 8px 4px 0; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
.t2ek-list { margin: 0; padding: 0; list-style: none; overflow: hidden; border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-card); background: var(--c45-v2-surface-default); }
.t2ek-list > li { display: flex; align-items: center; gap: 12px; min-height: 60px; padding: 10px var(--c45-v2-space-4); }
.t2ek-list > li + li { border-top: 1px solid var(--c45-v2-border-default); }
.t2ek-list > li > span:first-child { flex: 1; min-width: 0; }
.t2ek-list b { font-size: var(--sh-fs-md); font-weight: 600; color: var(--c45-v2-text-primary); }
.t2ek-list strong { font-size: 16px; font-weight: 700; color: var(--c45-v2-text-primary); font-variant-numeric: tabular-nums; }
.t2ek-in > b { flex: 1; }
.t2ek-in > span { flex: 0 0 170px; }
.t2ek-lab { display: block; margin-bottom: 6px; font-size: var(--sh-fs-sm); font-weight: 600; color: var(--c45-v2-text-primary); }
.t2ek-note { display: flex; gap: 8px; margin: 12px 4px 0; font-size: var(--sh-fs-xs); line-height: 17px; color: var(--c45-v2-text-secondary); }
.t2ek-note svg { flex: 0 0 auto; font-size: 16px; color: var(--c45-v2-text-muted); }
/* 1546-1546 */
.t2-retry { display: flex; flex-direction: column; align-items: center; gap: 16px; padding: 0 24px; text-align: center; }
/* 1572-1577 */
/* T2-F4 (2026-12-07): khung giá lỗi tải có "Thử lại"; SP-13 iPhone lỗi sàn / không áp được khung cửa hàng */
.t2pb-err p { margin: 0; }
.t2pb-err .t2-btn { height: 40px; }
.t2ek .t2ek-list > li.t2ek-err { min-height: 0; padding: 0 var(--c45-v2-space-4) 10px; border-top: 0; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-danger); }
.t2ek-warn { display: flex; gap: 8px; padding: 12px var(--c45-v2-space-4); border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-card); background: var(--c45-v2-neutral-50); font-size: var(--sh-fs-md); line-height: 22px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t2ek-warn svg { flex: 0 0 auto; margin-top: 3px; font-size: 16px; color: var(--c45-v2-text-muted); }
```

`formDialog`, `.t2fd*`, `.t2cl-head`, `.t2lc-close`: xem T2-F3 mục "Code prototype". Cỡ chữ (`shared/shell.css:7`): `--sh-fs-xs` 12, `-sm` 13, `-md` 14, `-lg` 16, `-h3` 18, `-label-sm` 11.

### Token CSS → Flutter (thêm vào bảng T2-F1…F3)

| CSS | Flutter |
|---|---|
| `fs-xs` 12/18 w700 (nhãn mục web) | `VTypography.caption.copyWith(fontWeight: FontWeight.w700, height: 18 / 12)` |
| `fs-md` 14/22 | `VTypography.bodyDefault` |
| `fs-sm` 13/20 | `VTypography.bodySmall` |
| `fs-lg` 16/24 | `VTypography.bodyDefault.copyWith(fontSize: 16, height: 24 / 16)` `// t2.css:953` (DS không có `bodyLarge`) |
| `fs-h3` 18 | `VTypography.headingH3` |
| 15 w600 / w700 (iPhone) | `bodyDefault.copyWith(fontSize: 15)` `// t2.css:1323, 1354` |
| 17 w600 (ô giá mới iPhone) | `bodyDefault.copyWith(fontSize: 17, fontWeight: FontWeight.w600)` `// t2.css:1347` |
| `border-brand` / `surface-brand` / `text-brand` | `colors.borderBrand` / `colors.surfaceBrand` / `colors.textBrand` |
| `border-strong` | `colors.borderStrong` |
| `neutral-50` / `neutral-150` | `VColors.neutral50` / `VColors.neutral150` |
| `surface-canvas` | `colors.background` |
| `surface-danger` / `text-danger` / `text-warning` / `text-success` | `colors.dangerBg` / `colors.danger` / `colors.warning` / `colors.success` |
| `radius-input` 8 / `radius-card` 12 / `radius-button` | `VRadius.input` / `VRadius.card` / `VRadius.button` |
| bo 6 (ô phân đoạn web), 10 (khung phân đoạn iPhone), 4 (hộp ghi chú) | số + `// t2.css:956, 1373, 480` |
| `0 8 24 rgba(14,17,22,.12)` (menu web) | `BoxShadow(offset: Offset(0, 8), blurRadius: 24, color: VColors.neutral900.withValues(alpha: .12))` `// t2.css:912` |
| `0 1 2 rgba(14,17,22,.08)` (ô phân đoạn chọn) | `BoxShadow(offset: Offset(0, 1), blurRadius: 2, color: VColors.neutral900.withValues(alpha: .08))` `// t2.css:959, 1375` |
| `elevation-e3` | `VShadows.e3` |
| viền ngoài 3 `surface-brand` (ô giá mới) | `BoxShadow(spreadRadius: 3, color: colors.surfaceBrand)` `// t2.css:1346` |
| `font-variant-numeric: tabular-nums` | `fontFeatures: [FontFeature.tabularFigures()]` |

Icon (`VIcons`, đã kiểm `src/foundations/icons/v_icons.dart`): `inventory`, `moreVert`, `add`, `arrowRight` → `arrowForward`, `chevronRight`, `info`, `ban`, `play`, `trash` → `delete`.

### Ánh xạ phần tử → Flutter

| Prototype | Flutter |
|---|---|
| `formDialog({ cls: 't2fd--600' \| '--760' \| '--680' })` | `ProductSubroutePage(maxWidth: 600 \| 760 \| 680)` (F2) + `ProductFormDialog` (F3) |
| `.t2un` / `.t2un h3` / `.t2un-chip` / `.t2un-note` | `UnitsWebBody`: `Column(khe 20)`; `_UnitsSectionLabel`; `_BaseUnitChip`; `VText(bodySmall)` |
| `.t2un-list` / `.t2un-row` / `.t2un-ic` / `.t2un-name i` / `.t2un-rate` / `.t2un-more` | `DecoratedBox(viền, bo 12)` + `_WebUnitRow` (`Key('conversion_unit_item_<id>')`); ô icon 32; `_OffPill('Đã tắt')`; `VText` số đều; `ProductUnitRowMenu(compact: false)` |
| `.t2un-menu` / `.t2um-menu` | `MenuAnchor` + `MenuItemButton` tự kiểu (Q9) |
| `.t2-addline` | `_AddLineButton` (viền 1 `primary` α .5, bo 8, đệm dọc 12, icon `add` 18 + chữ `primary`) — chép từ trang hiện tại |
| `.t2-inlinesave` / `.t2-skipbtn` | `Row(end, khe 8)`: `TextButton` "Huỷ" `textSecondary` + `VButton` |
| `.t2um-sec h2` / `.t2um-base` / `.t2um-card` / `.t2um-list > li` / `.t2um-add` / `.t2um-form` | `UnitsNarrowBody`: tiêu đề mục; khối brand; thẻ; `_NarrowUnitRow`; `_NarrowAddRow`; `Padding(16, biểu mẫu)` |
| `.t2bp` / `.t2bp-lbl` / `.t2bp-ro` / `.t2bp-arrow` / `.t2bp-note` | `BasePriceWebBody`: `Row(crossAxisAlignment: end, [Expanded, SizedBox(24, icon), Expanded])` |
| `.t2bm-rows li` / `.t2bm-in` / `b.is-up\|is-down\|is-mut` / `.t2bm-note` | `BasePriceNarrowBody`: `_RowsCard` + `_InlineMoneyInput` + `basePriceChangeText` (Q14) |
| `.t2-dashed` | `DashedBorderContainer` (có sẵn, viền `borderDefault`, bo 8, đệm 16) |
| `.t2pb-table` / `.t2pb-tr--head` / `.t2pb-tr` / `.t2pb-unit` / `.t2pb-act(.is-setup)` / `.t2pb-tr.is-off` / `.t2pb-offcell` | `PriceBandsWebBody`: `ClipRRect(bo 12)` + `Column` hàng `Row` với `Expanded(flex: 14/10/10/10)` + `SizedBox(96)`; `_BandActionButton(setup:)`; `_OffPill('Không hoạt động')` |
| `.t2pb-err` / `retryBody` | `_RetryBody(message, onRetry)` (`widgets/price/product_retry_body.dart`, dùng chung SP-09, SP-12) |
| `.t2kb-sec` / `.t2kb-list` / `.t2kb-row` / `.is-miss` / `.t2kb-link` / `li.is-off` | `PriceBandsNarrowBody`: `_BandGroup`, `_RowsCard`, `_PriceLine`, `_BandLinkRow` (InkWell, `chevronRight`) |
| `.t2eb-base` / `.t2eb-seg` / `.t2eb-desc` / `.t2eb-box` | `EditBandWebBody`: ô giá cơ sở; `ProductSegmentedChoice(style: web)`; `VText`; `DecoratedBox` chi tiết |
| `.t2-pricerow(--plain)` / `.t2-ratiorow` / `.t2-w120` / `.t2-moneyrow` / `.t2-notebox` / `.t2-divider` | `_PlainPriceRow`; `Row([SizedBox(120, VTextField(suffix '%')), 12, VText('= …')])`; `Row([Expanded(flex 2), Expanded(flex 3, VMoneyField(textAlign: right))])`; `_NoteBox`; `Divider(height 1)` |
| `.t2ek-base` / `.t2ek-h` / `.t2ek-seg` / `.t2ek-list li` / `.t2ek-in` / `.t2ek-err` / `.t2ek-note` / `.t2ek-warn` | `EditBandNarrowBody`: dòng giá cơ sở; `_SectionHeading`; `ProductSegmentedChoice(style: iphone)`; `_ResultRow`; `_MoneyInputRow`; `VText(danger)`; `_InfoNote`; `_WarnBox` |
| `sheet(UNIT_SHEETS[…])` / `sheet(overwriteSheet())` | 5 hàm `show` rẽ `isWideLayout` (Q26) |
| `formBar` (iPhone) | `ProductFormBottomBar` (giữ) |

## Bảng "Đang làm gì"

| Thứ bị thay / xoá | Đang làm gì | Sau khi sửa nằm ở đâu | Test giữ hành vi |
|---|---|---|---|
| 4 route top-level | Trang toàn màn ngoài khung; thiếu `extra` → về PCC | Route con ở navigator gốc (Q1), SP-13 con của SP-12 | có sẵn `catalog_5w_behavior_preservation_test.dart` nhóm `subScreens` (`measurement-units`, `manual-base-price`, `price-bands`, `price-bands/edit`), `product_readiness_checklist_page_test.dart` (route giả 63-76: đổi thành con của `/products/items/:productId`) |
| `ProductMeasurementUnitsPage` + `ProductConversionUnitItem` + bottom bar | 2 thẻ; nhấn giữ mở 3 nút; thêm / tắt / bật / xoá / chặn xoá; chân chỉ `pop` | Hai thân (Q7, Q8), menu ⋮ (Q9), chân lưu thật (Q10), tải lỗi (Q11) | có sẵn `product_measurement_units_e2e_test.dart` (đổi `longPress` → `tap` trên `btn_expand_conversion_unit_*` ở `fr03_01`, `fr04_01`), `product_measurement_units_cubit_test.dart`, `product_conversion_unit_delete_blocked_dialog_test.dart` |
| `ProductManualBasePricePage` | Thẻ ô hiện tại + ô tiền; kiểm trống / âm; toast + `pop` | Hai thân (Q12, Q13) | có sẵn `product_manual_base_price_page_test.dart` (`b1_*`, `g3_*`, `g4_*`), `product_manual_base_price_e2e_test.dart`, `product_manual_base_price_cubit_test.dart` |
| `ProductPriceBandsPage` | Thẻ từng đơn vị; "Sửa" chữ xanh; `await push` rồi tải lại; lỗi một dòng chữ | Hai thân (Q15, Q16), tải lại khi trở lại trên cùng (Q5), chờ giá (Q17), thứ tự (Q18) | có sẵn `product_price_bands_e2e_test.dart` (2 ca), `product_price_bands_cubit_test.dart` |
| `EditProductUnitPriceBandPage` + selector + 3 section | `VChoiceList`; ô tỷ lệ / tiền; ghi đè; `pop(true)` | Hai thân (Q19, Q20), phân đoạn (Q25), lỗi sàn (Q21), lý do cửa hàng (Q22), tỷ lệ (Q24) | có sẵn `edit_product_unit_price_band_e2e_test.dart` (3 ca), `edit_product_unit_price_band_cubit_test.dart` |
| 5 sheet xác nhận | `showVAdaptiveSheet` (≥ 1024 hộp thoại) | Rẽ `isWideLayout` (Q26) | có sẵn `product_conversion_unit_delete_blocked_dialog_test.dart`; e2e trên |

## Review Focus

1. **Đang gõ ĐVT cơ sở "Hộp" rồi bấm "Lưu thay đổi" ở chân**: ĐVT được lưu ("Đã lưu đơn vị cơ sở"), màn đóng, PCC hiện "hộp". Gõ "hộp" khi danh mục đã có "Hộp" → dùng đơn vị có sẵn. Test Task 3 `footer_saves_typed_base_unit`.
2. **Web 1280: PCC → Khung giá → "Sửa" ở "thùng" → Back trình duyệt**: hộp SP-13 đóng, hộp SP-12 hiện lại **một** nền mờ, danh sách tải lại; lưu ở SP-13 → SP-12 thấy giá mới. Test Task 2 `edit_over_bands_single_scrim`, `browser_back_reloads_bands`.
3. **Mở khung "Tự động riêng" sàn 0 %, niêm yết 12,5 %**: ô hiện "0" và "12,5"; đổi niêm yết "10" → lỗi sàn không hiện (0 ≤ 10); gõ sàn "15" → "Tỷ lệ giá sàn không được lớn hơn tỷ lệ giá niêm yết.", lưu mờ. Test Task 1 `margin_*`, Task 5 `floor_error_under_field`.
4. **Sản phẩm chưa có giá cơ sở, khung "hộp" đã cấu hình "Tự động riêng"**: SP-12 "Sửa" + "Đã cấu hình – chờ Giá cơ sở" / "Chờ giá cơ sở"; SP-13 chọn "Giá cửa hàng" → "Chưa có Giá cơ sở. Khung sẽ được lưu và tự tính giá khi có Giá cơ sở.", lưu **bật** → `set_product_unit_price_band(ruleBased)`, SP-12 hiện khung chờ; khung đang thủ công → hỏi ghi đè trước (Q22). Test Task 5 `pending_band_*`, `store_unavailable_reason`, `store_pending_save_*`.
5. **Tải đơn vị lỗi**: câu + "Thử lại", không chân; bấm → tải lại, hiện danh sách. Test Task 3 `units_load_error_retry`.

---

### Task 0: Test giữ hành vi trên code sau T2-F3

**Files:**
- Create: `apps/erp/test/features/catalog/presentation/t2f4_behavior_preservation_test.dart`

**Interfaces:**
- Consumes: `test/features/catalog/support/catalog_router_harness.dart` (`appRouter` thật), `test/features/catalog/support/fake_catalog_backend.dart`, `test/features/catalog/support/recording_catalog_repositories.dart`. Chỉ tìm theo chữ / `Key` có sẵn. Ba hàm gom chỗ chữ / thao tác sẽ đổi: `openUnitActions(tester, id)` (sau F3: `longPress` `btn_expand_conversion_unit_<id>`; Task 3 đổi thành `tap`), `openBandEdit(tester, unit)` (sau F3: chạm "Sửa" / "Thiết lập" trong thẻ đơn vị; Task 5: iPhone "Sửa khung giá" / "Thiết lập khung giá"), `selectMethod(tester, PriceBandCalculationType)` (sau F3: chữ `VChoiceList` dài; Task 5: chữ ô phân đoạn iPhone "Giá cửa hàng" / "Tự động riêng" / "Thủ công"). Các ca chỉ gọi 3 hàm này.

- [ ] **Step 1: Viết ca** (390 × 844, sản phẩm `p1` có ĐVT "hộp", quy đổi "thùng" 20, giá cơ sở 80.000, khung "hộp" thủ công 125.000 / 110.000; `p3` thiếu ĐVT):

```dart
testWidgets('t0_units_add_conversion', …)          // PCC p1 → 'Đơn vị' → btn_add_conversion_unit → tên 'lốc', tỉ lệ '5' → btn_submit_conversion_unit → toast 'Đã cập nhật đơn vị quy đổi', có 'lốc'
testWidgets('t0_units_add_same_as_base', …)        // tên 'hộp' → toast 'Không thể dùng đơn vị cơ sở làm đơn vị quy đổi'
testWidgets('t0_units_deactivate', …)              // openUnitActions(thùng) → btn_toggle → btn_confirm_deactivate_conversion_unit → 'Đã tắt' trong conversion_unit_item_<thùng>
testWidgets('t0_units_delete_blocked_deactivate', …) // backend ném product_conversion_unit_delete_blocked → 'Không thể xóa đơn vị' → btn_suggest_deactivate_conversion_unit → 'Đã tắt'
testWidgets('t0_base_unit_set_from_checklist', …)  // p3 banner → checklist → CTA 'Thiết lập đơn vị cơ sở' → nút 'Thiết lập đơn vị cơ sở' (SP-09) → input_base_unit_name 'Hộp' → 'Lưu' → toast 'Đã lưu đơn vị cơ sở'
testWidgets('t0_base_price_save', …)               // 'Giá cơ sở' → input_base_price_amount '85000' → btn_manual_base_price_save → toast 'Đã lưu giá cơ sở', URL '/products/items/p1'
testWidgets('t0_bands_edit_manual_save', …)        // 'Khung giá' → 'Sửa' (hộp) → 'Nhập thủ công' → niêm yết 130000 → btn_price_band_save → toast 'Đã cập nhật khung giá bán.', SP-12 hiện '130,000 đ'
testWidgets('t0_bands_overwrite', …)               // khung thủ công → 'Theo khung giá cửa hàng' → lưu → dlg_price_band_overwrite 'Niêm yết hiện tại: 125,000 đ' → btn_price_band_overwrite_confirm → toast
testWidgets('t0_checklist_ctas', …)                // nhãn CTA lấy từ logic/product_readiness.dart (review 2026-12-08): p3 'Thiết lập đơn vị cơ sở' → URL kết thúc '/measurement-units'; thiếu giá 'Thiết lập Giá cơ sở' (G hoa) → '/manual-base-price'; thiếu khung 'Thiết lập giá' → '/price-bands'
```

- [ ] **Step 2: Chạy, xanh trên code sau F3** — `cd apps/erp && flutter test test/features/catalog/presentation/t2f4_behavior_preservation_test.dart`. Ghi tên ca ở Kết quả. Sau Task 5 các ca phải còn xanh — **chỉ đổi thân 3 hàm gom** (Task 3, Task 5), không đổi ca.

### Task 1: Hàm thuần + cubit

**Files:**
- Create: `apps/erp/lib/features/catalog/presentation/utils/product_price_text.dart` (`PriceChangeTone`, `basePriceChangeText` — dùng `formatCatalogCurrency`, review 2026-12-08), `apps/erp/lib/features/catalog/logic/product_price_view.dart` (`percentOverBase`, `formatMarginInput`, `parseMarginInput`, `storeRuleUnavailableMessage`, `sortedPriceBandRows`), `logic/product_units_view.dart` (`formatConversionRate` — chuyển từ `ProductConversionUnitItem._formatRate`, `unitsFooterSaveEnabled`)
- Modify: `apps/erp/lib/features/catalog/data/models/price_band.dart` (`isPending`), `logic/product_measurement_units_cubit.dart` + `_state.dart` (Q11), `logic/edit_product_unit_price_band_cubit.dart` + `_state.dart` (`floorError`, `suggestionFailed`, lưu khung cửa hàng chờ + hỏi ghi đè; Q21, Q22), `logic/catalog_rules.dart` (`checkUnitPriceBand` nhận `ruleBased` không giá, Q22c)
- Test: Create `test/features/catalog/logic/product_price_view_test.dart`, `logic/product_units_view_test.dart`, `test/features/catalog/presentation/utils/product_price_text_test.dart` (`change_text`); Modify `logic/product_measurement_units_cubit_test.dart`, `logic/edit_product_unit_price_band_cubit_test.dart`, `logic/catalog_rules_test.dart`, `data/` (ca `isPending` cạnh test `ProductUnitPriceBandRowDto.fromRow` có sẵn — `grep -rln "ProductUnitPriceBandRowDto" test`)

**Interfaces:**
- Produces:
  - `enum PriceChangeTone { up, down, muted }`; `({String text, PriceChangeTone tone}) basePriceChangeText(double? current, int? next)`.
  - `String? percentOverBase(int? price, double base)`; `String formatMarginInput(double? v)`; `double? parseMarginInput(String s)`.
  - `String? storeRuleUnavailableMessage(EditProductUnitPriceBandLoaded s)`; `List<ProductUnitPriceBandRowDto> sortedPriceBandRows(List<ProductUnitPriceBandRowDto> rows)`.
  - `String formatConversionRate(double r)`; `bool unitsFooterSaveEnabled({required bool persisted, required bool editingBase, required String baseInput, required String baseName, required bool adding, required String convName})`.
  - `ProductUnitPriceBandRowDto.isPending`; `ProductMeasurementUnitsState.unitsStatus`, `.unitsError`, `.unitsCanRetry`; `ProductMeasurementUnitsCubit.retry()`; `EditProductUnitPriceBandLoaded.floorError`, `.suggestionFailed`.

- [ ] **Step 1: Viết test (đỏ)**

```dart
// product_price_text_test.dart
test('change_text', …)        // (80000, 85000) → ('+5,000 đ (+6,3%)', up); (80000, 72000) → ('−8,000 đ (−10%)', down); (80000, 80000) → ('Chưa đổi', muted); (null, 85000) / (80000, null) → ('—', muted); (0, 45000) → ('+45,000 đ', up)
// product_price_view_test.dart
test('percent_over_base', …)  // (102400, 80000) → '+28% so với giá cơ sở'; (72000, 80000) → '−10% so với giá cơ sở'; (100, 0) → null; (null, 80000) → null
test('margin_format_parse', …)// format: null → '', 0 → '0', 25 → '25', 12.5 → '12,5', 12.345 → '12,35', 0.07 * 100 → '7', 0.125 * 100 → '12,5'; parse: '12,5' → 12.5, '12.5' → 12.5, '' → null, 'a' → null
test('store_unavailable', …)  // canSuggest → null; suggestionFailed → 'Không thể tải gợi ý giá.'; basePrice 0 → 'Chưa có Giá cơ sở. Khung sẽ được lưu và tự tính giá khi có Giá cơ sở.'; ruleId null → 'Cửa hàng chưa cấu hình khung giá. Khung sẽ được lưu …'; ruleId có → 'Khung giá cửa hàng đang không hoạt động. Khung sẽ được lưu …'
test('sorted_rows', …)        // [thùng(active), két(inactive), hộp(base)] → [hộp, thùng, két]
// product_units_view_test.dart
test('rate', …)               // 20 → '20'; 2.5 → '2.5'
test('footer_enabled', …)     // như prototype unitsSaveEnabled + adding: (adding, ' ') → false; (adding, 'Thùng') → true; (editingBase 'HỘP', base 'hộp') → false
// price_band row
test('is_pending', …)         // (review 2026-12-08: khung chờ có giá 0, không NULL) customConfig list 0 active → true; ruleBased list 0 → true; manual list 0 → false; customConfig list 102400 → false; source_type null → false; inactive → false
test('auto_floor_zero_is_none', …) // customConfig floor_after_vat 0, floor_markup_ratio null → cột sàn coi như không có
// product_measurement_units_cubit_test.dart
test('units load failure → failure + retry reloads', …) // listProductUnits ném → unitsStatus failure, unitsError câu; retry() → gọi lại listProductUnits + listTenantUnits; lần 2 ok → success
test('no permission → cannot retry', …)
// edit_product_unit_price_band_cubit_test.dart
test('floor_error_manual', …) // list 125000 floor 130000 → floorError 'Giá sàn không được lớn hơn giá niêm yết.', canSubmit false
test('floor_error_custom', …) // list 10 floor 15 → 'Tỷ lệ giá sàn không được lớn hơn tỷ lệ giá niêm yết.'
test('suggestion_failed_flag', …) // suggestUnitPrice ném → Loaded.suggestionFailed true, storeRule canSubmit false
test('store_pending_save', …)     // canSuggest false, basePrice 0, isNewPriceBand → canSubmit true; save → setUnitPriceBand(sourceType: ruleBased, giá / tỷ lệ null), không gọi applyStorePriceRule → Success
test('store_pending_overwrite_manual', …) // khung hiện tại manual 125000 → save → NeedsOverwriteConfirm(existingListAfterVat 125000), chưa gọi repo; confirmOverwrite → setUnitPriceBand(ruleBased)
test('store_can_suggest_uses_apply', …)   // canSuggest true → applyStorePriceRule như cũ
// catalog_rules_test.dart (có sẵn)
test('check_rule_based_pending', …) // checkUnitPriceBand(ruleBased, mọi giá / tỷ lệ null) không ném; ruleBased có listAfterVat → ném
test('pending_band_not_new', …)   // loadInitialData(isNewPriceBand: false, currentSourceType: customConfig, currentListAfterVat: null — trang không truyền 0 của khung chờ, Q17) → chưa sửa thì canSubmit false
test('initial_margin_rounded', …) // currentListMarkupRatio 0.07 → customBaseMargin 7.0; updateCustomBaseMargin(7) → hasChanges false
```

- [ ] **Step 2: Chạy, đỏ** — `cd apps/erp && flutter test test/features/catalog/logic/ test/features/catalog/data/`
- [ ] **Step 3: Cài đặt** Q11, Q14, Q17, Q18, Q21–Q24. `formatCatalogCurrency` dùng cho tiền. `basePriceChangeText`: `d = next - current`; `pct = (d / current * 1000).round() / 10` → chuỗi bỏ ".0", đổi "." → ",".
- [ ] **Step 4: Chạy, xanh** — lệnh Step 2

### Task 2: Route + hộp thoại chồng + sheet xác nhận

**Files:**
- Modify: `apps/erp/lib/core/router/app_router.dart` (Q1: xoá 4 route top-level; thêm dưới `':productId'` và `/products/items/:productId/view`), `catalog/presentation/routing/product_subroute_page.dart` (F2: `hideWhenCovered`, Q4), `ProductPccActions` (F2, `widgets/pcc/product_pcc_parts.dart`: Q2, Q3), `pages/product_readiness_checklist_page.dart` (3 CTA: Q2), `pages/product_price_bands_page.dart` (đẩy SP-13 theo Q2, tải lại Q5 — bỏ `await push`), 5 file sheet (Q26: `product_conversion_unit_deactivate/reactivate/delete_confirm_dialog.dart`, `_delete_blocked_dialog.dart`, `price_band_overwrite_dialog.dart`)
- Modify (harness): `test/features/catalog/presentation/pages/product_readiness_checklist_page_test.dart` (route giả 63-76 thành con của `/products/items/:productId`); `catalog_e2e_harness.dart` giữ đường dẫn top-level riêng (trang chạy được ngoài `ProductSubroutePage`, `maybeOf` → khuôn hẹp)
- Test: Create `apps/erp/test/features/catalog/presentation/routing/product_price_subroute_test.dart`, `widgets/units/unit_confirm_sheets_test.dart`

**Interfaces:**
- Consumes: F2 `ProductSubroutePage`, `ProductPccLocation`; F3 `productPccBase`.
- Produces: `ProductSubroutePage({…, bool hideWhenCovered = false})`.

- [ ] **Step 1: Viết test (đỏ)** — router thật, fake backend

```dart
for (final x in ['measurement-units', 'manual-base-price', 'price-bands']) {
  testWidgets('${x}_dialog_over_area_at_1280', …)   // PCC p1 → chạm dòng tương ứng → ProductRouteDialog; bảng + ngăn PCC vẫn trong cây (skipOffstage: false)
  testWidgets('${x}_full_page_at_390', …)           // không ProductRouteDialog; có ←
}
testWidgets('edit_push_keeps_parent', …)            // SP-12 → 'Sửa' (push với EditProductUnitPriceBandRouteArgs) → URL '/products/items/p1/price-bands/edit'; ProductPriceBandsPage vẫn trong cây (skipOffstage: false); không lỗi ép kiểu
testWidgets('bands_without_extra', …)               // go('/products/items/p1/price-bands') không extra → mở SP-12 (không về PCC), không phụ đề; go('/products/items/p1/price-bands/edit') không extra → '/products/items/p1/price-bands'
testWidgets('edit_over_bands_single_scrim', …)       // 1280: Khung giá → 'Sửa' → URL '/products/items/p1/price-bands/edit'; đúng 1 ProductRouteDialog hiện (findsOneWidget, skipOffstage true) có 'Khung giá bán' + 'Amoxicillin 500mg · hộp'; đúng 1 nền mờ
testWidgets('browser_back_reloads_bands', …)         // từ edit, router.go('/products/items/p1/price-bands') (không extra, như Back trình duyệt) → hộp SP-12 hiện, phụ đề 'Amoxicillin 500mg' còn; listUnitPriceBands gọi thêm 1 lần
testWidgets('save_edit_reloads_bands_once', …)       // lưu SP-13 → về SP-12, listUnitPriceBands +1 đúng 1 lần
testWidgets('view_pushes_view_paths', …)             // push '/products/items/p1/view' → 'Khung giá' → URL '/products/items/p1/view/price-bands' → 'Sửa' → '/products/items/p1/view/price-bands/edit'
testWidgets('no_extra_redirects', …)                 // go('/products/items/p1/measurement-units') không extra → '/products/items/p1'; go('/products/items/p1/view/manual-base-price') → '/products/items/p1/view'
testWidgets('back_closes_dialog_reloads_pcc_once', …)// 1280 Giá cơ sở, router.go('/products/items/p1') → hộp đóng, getControlCenter +1 đúng 1 lần
testWidgets('esc_closes_menu_not_dialog', …)         // (review 2026-12-08) 1280 Đơn vị → bấm ⋮ bằng chuột → Esc: menu đóng, hộp SP-09 còn (Esc của ProductSubroutePage là maybePop; MenuAnchor phải bắt DismissIntent trước); Esc lần 2 → hộp đóng
// unit_confirm_sheets_test.dart
for (final w in [390.0, 900.0, 1280.0]) testWidgets('confirm_sheets_$w', …) // 390 → BottomSheet; 900, 1280 → VSheetDialog; 5 hàm show; chữ + Key giữ; overwrite rộng không tiêu đề ở đầu hộp
```

- [ ] **Step 2: Chạy, đỏ** — `cd apps/erp && flutter test test/features/catalog/presentation/routing/product_price_subroute_test.dart test/features/catalog/presentation/widgets/units/unit_confirm_sheets_test.dart`
- [ ] **Step 3: Cài đặt** Q1–Q5, Q26. Bốn trang tạm thời: `isDialog` → `ProductFormDialog(title, subtitle, groups: [<thân hiện có>], footer: …)`, không → khuôn hiện có (thân mới ở Task 3–5).
- [ ] **Step 4: Chạy, xanh** — lệnh Step 2 + `flutter test test/features/catalog/presentation/catalog_5w_behavior_preservation_test.dart test/features/catalog/presentation/pages/product_readiness_checklist_page_test.dart test/features/catalog/presentation/widgets/product_conversion_unit_delete_blocked_dialog_test.dart test/features/catalog/presentation/t2f4_behavior_preservation_test.dart`

### Task 3: Đơn vị đo lường (web + iPhone, menu ⋮, chân lưu thật)

**Files:**
- Create: `apps/erp/lib/features/catalog/presentation/widgets/units/units_web_body.dart` (`UnitsWebBody`), `units/units_narrow_body.dart` (`UnitsNarrowBody`), `units/product_unit_row_menu.dart` (`ProductUnitRowMenu`), `units/unit_inline_forms.dart` (`BaseUnitInlineForm`, `ConversionUnitInlineForm`, `_AddLineButton`), `widgets/price/product_retry_body.dart` (`ProductRetryBody`)
- Modify: `apps/erp/lib/features/catalog/presentation/pages/product_measurement_units_page.dart` (Q4 của F3: một State; Q7–Q11)
- Delete: `widgets/product_conversion_unit_item.dart`, `widgets/product_measurement_units_bottom_bar.dart`
- Test: Create `test/features/catalog/presentation/pages/product_measurement_units_page_test.dart`; Modify `pages/product_measurement_units_e2e_test.dart` (`longPress` → `tap` ở `fr03_01`, `fr04_01`; giữ kỳ vọng), `t2f4_behavior_preservation_test.dart` (`openUnitActions` → `tap`)

**Interfaces:**
- Consumes: Task 1 (`unitsStatus`, `retry`, `formatConversionRate`, `unitsFooterSaveEnabled`), F3 `ProductFormDialog`, `ProductFormDialogFooter`.
- Produces: `UnitsWebBody` / `UnitsNarrowBody({required ProductMeasurementUnitsState state, required UnitsFormController form, required void Function(ProductUnitDto) onToggle, required void Function(ProductUnitDto) onDelete, required VoidCallback onRetry})` — `UnitsFormController` (State trang giữ): `editingBase`, `adding`, 3 `TextEditingController`, `onStartBase`, `onCancelBase`, `onSaveBase`, `onStartAdd`, `onCancelAdd`, `onSubmitAdd`; `ProductRetryBody({required String message, VoidCallback? onRetry, bool dialog = false})`.

- [ ] **Step 1: Viết test (đỏ)** — dựng trang trong `ProductSubrouteScope(isDialog: true|false)`, repository giả:

```dart
for (final dialog in [true, false]) {
  testWidgets('layout_${dialog ? 'web' : 'narrow'}', …)   // web: 'ĐƠN VỊ CƠ SỞ', chip 'hộp', 'ĐƠN VỊ QUY ĐỔI (3)', '20 x hộp'; narrow: 'Đơn vị cơ sở', 'Đơn vị quy đổi (3)', '= 20 hộp'; không 'giữ để mở'
  testWidgets('menu_opens_on_tap_$dialog', …)            // tap btn_expand_conversion_unit_<thùng> → 'Tắt đơn vị', 'Xoá'; két (tắt) → 'Bật đơn vị'; Esc đóng
  testWidgets('off_unit_badge_$dialog', …)               // két: 'Đã tắt'
  testWidgets('footer_saves_typed_base_unit_$dialog', …) // sản phẩm chưa ĐVT: 'Thiết lập đơn vị cơ sở' → gõ 'Hộp' → 'Lưu thay đổi' (chân) → setBaseUnit gọi 1 lần; sau success → pop
  testWidgets('footer_saves_typed_conversion_$dialog', …)// đang thêm 'lốc' / '5' → chân 'Lưu thay đổi' → addConversionUnit; lỗi 'Tỷ lệ quy đổi phải > 0' (tỉ lệ trống) → toast, không pop
  testWidgets('footer_disabled_initially_$dialog', …)
  testWidgets('units_load_error_retry_$dialog', …)       // listProductUnits ném → câu + 'Thử lại', web không 'Lưu thay đổi'; bấm → danh sách
}
testWidgets('text scale 2 at 320 no overflow', …)       // narrow, đang thêm quy đổi
```

- [ ] **Step 2: Chạy, đỏ** — `cd apps/erp && flutter test test/features/catalog/presentation/pages/product_measurement_units_page_test.dart`
- [ ] **Step 3: Cài đặt** theo "Code prototype", bảng ánh xạ, Q7–Q11.
- [ ] **Step 4: Chạy, xanh** — lệnh Step 2 + `flutter test test/features/catalog/presentation/pages/product_measurement_units_e2e_test.dart test/features/catalog/presentation/t2f4_behavior_preservation_test.dart test/features/catalog/logic/product_measurement_units_cubit_test.dart`

### Task 4: Giá cơ sở (web + iPhone)

**Files:**
- Create: `apps/erp/lib/features/catalog/presentation/widgets/price/base_price_web_body.dart` (`BasePriceWebBody`), `price/base_price_narrow_body.dart` (`BasePriceNarrowBody`, `_InlineMoneyInput`), `price/base_unit_required_box.dart` (`BaseUnitRequiredBox(kind: basePrice \| priceBands)` — khung viền đứt + RichText, dùng chung SP-11, SP-12)
- Modify: `apps/erp/lib/features/catalog/presentation/pages/product_manual_base_price_page.dart` (một State, Q6, Q12–Q14)
- Test: Modify `test/features/catalog/presentation/pages/product_manual_base_price_page_test.dart` (3 ca có sẵn chạy cả 2 khuôn)

**Interfaces:**
- Consumes: Task 1 `basePriceChangeText`; F3 khung hộp thoại.
- Produces: `BasePriceWebBody({required String? currentText, required String unit, required TextEditingController controller})`; `BasePriceNarrowBody({…cùng…, required double? current})`.

- [ ] **Step 1: Viết test (đỏ)**

```dart
for (final dialog in [true, false]) {
  testWidgets('labels_$dialog', …)            // web: 'Giá cơ sở hiện tại', 'Giá cơ sở mới (đ / 1 hộp)', '80,000 đ'; narrow: 'Giá hiện tại', 'Giá mới', 'Thay đổi', 'đ / hộp'; cả hai câu ghi chú '(hộp).'
  testWidgets('change_row_updates_$dialog', …) // narrow: gõ '85000' → '+5,000 đ (+6,3%)'; web không có dòng 'Thay đổi'
  testWidgets('save_disabled_until_change_$dialog', …)
  testWidgets('no_unit_dashed_$dialog', …)    // không ĐVT: 'Cần thiết lập ', 'đơn vị cơ sở' đậm; lưu mờ
}
testWidgets('text scale 2 at 320 no overflow', …)
```

- [ ] **Step 2: Chạy, đỏ** — `cd apps/erp && flutter test test/features/catalog/presentation/pages/product_manual_base_price_page_test.dart`
- [ ] **Step 3: Cài đặt** Q12–Q14.
- [ ] **Step 4: Chạy, xanh** — lệnh Step 2 + `flutter test test/features/catalog/presentation/pages/product_manual_base_price_e2e_test.dart test/features/catalog/presentation/t2f4_behavior_preservation_test.dart`

### Task 5: Khung giá + sửa khung giá (web + iPhone)

**Files:**
- Create: `apps/erp/lib/features/catalog/presentation/widgets/price/price_bands_web_body.dart`, `price/price_bands_narrow_body.dart`, `price/edit_band_web_body.dart`, `price/edit_band_narrow_body.dart`, `price/product_segmented_choice.dart` (Q25)
- Modify: `apps/erp/lib/features/catalog/presentation/pages/product_price_bands_page.dart` (Q6, Q15–Q18), `pages/edit_product_unit_price_band_page.dart` (một State giữ 4 controller, Q19–Q24)
- Delete: `widgets/price_band_calculation_type_selector.dart`, `price_band_store_rule_section.dart`, `price_band_custom_config_section.dart`, `price_band_manual_section.dart`
- Test: Create `test/features/catalog/presentation/pages/product_price_bands_page_test.dart`, `pages/edit_product_unit_price_band_page_test.dart`; Modify `pages/edit_product_unit_price_band_e2e_test.dart` (chọn cách tính bằng chữ ô phân đoạn — cùng chữ ở web, chữ ngắn ở iPhone: ca e2e chạy 390 → "Tự động riêng"; `g5_store_rule_help_text` giữ), `t2f4_behavior_preservation_test.dart` (thân `openBandEdit`, `selectMethod`)

**Interfaces:**
- Consumes: Task 1 (`isPending`, `sortedPriceBandRows`, `floorError`, `storeRuleUnavailableMessage`, `percentOverBase`, `formatMarginInput`, `parseMarginInput`), Task 2 (đẩy SP-13), Task 4 (`BaseUnitRequiredBox`), Task 3 (`ProductRetryBody`).
- Produces: `enum ProductSegmentStyle { web, iphone }`; `ProductSegmentedChoice<T>(…)`; `PriceBandsWebBody` / `PriceBandsNarrowBody({required ProductPriceBandsState state, required ValueChanged<ProductUnitPriceBandRowDto> onEdit, required VoidCallback onRetry})`; `EditBandWebBody` / `EditBandNarrowBody({required EditProductUnitPriceBandLoaded state, required String unitName, required EditBandControllers controllers, required EditProductUnitPriceBandCubit cubit})`.

- [ ] **Step 1: Viết test (đỏ)**

```dart
// product_price_bands_page_test.dart
for (final dialog in [true, false]) {
  testWidgets('rows_$dialog', …)               // web: tiêu đề cột 'Đơn vị','Giá cơ sở','Giá niêm yết','Giá sàn'; hộp 'Sửa', thùng 'Thiết lập'; narrow: 'hộp', ' · đơn vị cơ sở', 'Sửa khung giá', 'Thiết lập khung giá', thiếu → 'Chưa có'
  testWidgets('inactive_last_$dialog', …)      // két tắt nằm cuối dù máy chủ trả giữa; 'Không hoạt động'
  testWidgets('pending_band_$dialog', …)       // customConfig list 0 / floor 0, basePrice null: web 'Đã cấu hình – chờ Giá cơ sở' + 'Sửa', không '0 đ'; narrow 'Chờ giá cơ sở' + 'Sửa khung giá'
  testWidgets('pending_store_rule_$dialog', …) // ruleBased list 0, basePrice có: web 'Chờ khung giá cửa hàng'; narrow 'Chờ khung cửa hàng'
  testWidgets('error_retry_$dialog', …)        // Failure → câu + 'Thử lại' → loadPriceBands
  testWidgets('loading_$dialog', …)
}
testWidgets('web_no_footer', …)                // dialog: không 'Lưu thay đổi'
// edit_product_unit_price_band_page_test.dart
for (final dialog in [true, false]) {
  testWidgets('segment_labels_$dialog', …)     // web 3 chữ dài; narrow 'Giá cửa hàng','Tự động riêng','Thủ công'; mô tả lựa chọn đang bật
  testWidgets('store_percent_rows_$dialog', …) // web '28%', '102,400 đ'; narrow '+28% so với giá cơ sở'
  testWidgets('store_unavailable_reason_$dialog', …) // canSuggest false, basePrice 0 → 'Chưa có Giá cơ sở. Khung sẽ được lưu và tự tính giá khi có Giá cơ sở.'; btn_price_band_save bật (khung mới); suggestionFailed → 'Không thể tải gợi ý giá.', lưu tắt
  testWidgets('store_pending_save_$dialog', …)  // bấm btn_price_band_save → setUnitPriceBand(ruleBased) → toast 'Đã cập nhật khung giá bán.', pop(true)
  testWidgets('floor_error_under_field_$dialog', …)  // thủ công 125,000 / 130,000 → câu dưới ô sàn; lưu tắt
  testWidgets('margin_zero_and_decimal_$dialog', …)  // mở customConfig ratios 0.125 / 0 → ô '12,5' và '0'
  testWidgets('pending_note_$dialog', …)        // customConfig basePrice 0 → 'Cấu hình sẽ được lưu và tự tính giá khi có Giá cơ sở.', '= —' (web) / '—' (narrow)
  testWidgets('resize_keeps_input_$dialog', …)  // router thật: gõ niêm yết 130000 ở 1280 → 700 → ô còn '130,000'
}
testWidgets('web_subtitle_has_unit', …)         // 'Amoxicillin 500mg · hộp'
testWidgets('text scale 2 at 320 no overflow', …) // narrow, cả 3 cách tính
```

- [ ] **Step 2: Chạy, đỏ** — `cd apps/erp && flutter test test/features/catalog/presentation/pages/product_price_bands_page_test.dart test/features/catalog/presentation/pages/edit_product_unit_price_band_page_test.dart`
- [ ] **Step 3: Cài đặt** theo "Code prototype", bảng ánh xạ, Q15–Q25. `VMoneyField` thủ công giữ kiểu ô hiện có; ô `%` `keyboardType: TextInputType.numberWithOptions(decimal: true)`, `onChanged: (v) => cubit.updateCustom…(parseMarginInput(v))`.
- [ ] **Step 4: Chạy, xanh** — lệnh Step 2 + `flutter test test/features/catalog/presentation/pages/edit_product_unit_price_band_e2e_test.dart test/features/catalog/presentation/pages/product_price_bands_e2e_test.dart test/features/catalog/logic/edit_product_unit_price_band_cubit_test.dart test/features/catalog/logic/product_price_bands_cubit_test.dart test/features/catalog/presentation/t2f4_behavior_preservation_test.dart`

### Task 6: Golden + đối chiếu ảnh + tài liệu

**Files:**
- Create: `apps/erp/test/features/catalog/presentation/t2f4_price_units_golden_test.dart`
- Modify: `docs/refactor/PLAN.md` (dòng Theme 2: T2-F4 trạng thái), `docs/refactor/CHECKLIST.md` (SP-09, SP-11…13), `docs/requirements/TH-02-san-pham-va-gia-ban.md` (US-04.3 FR-01 "Nút ⋮ của một đơn vị mở menu: 'Tắt đơn vị' / 'Bật đơn vị', 'Xoá'" — bỏ "nhấn giữ", "Đóng"; 5.7 SP09-E02 "nút ⋮ → menu", SP09-E03 bỏ "Đóng", thêm U-07 "Lỗi tải: câu + 'Thử lại'"; US-04.1 thêm "FR-05: 'Lưu thay đổi' ở chân lưu biểu mẫu đang mở rồi đóng"; US-06.2 thêm FR-06 "Lỗi tải: câu + 'Thử lại'" và ghi khung chờ hiện 'Đã cấu hình – chờ Giá cơ sở' / 'Chờ giá cơ sở', nút 'Sửa'; US-06.3 AC-01/AC-02 ghi "câu hiện dưới ô sàn", thêm FR-08 lý do không áp được khung cửa hàng và lưu khung cửa hàng chờ (Q22, người dùng chốt B 2026-12-08); US-06.2 FR-03 ghi lệch đã biết "RPC `list_product_unit_price_bands` chưa trả đơn vị đã tắt — giữ (người dùng chốt A 2026-12-08)"; KI-22 ghi rõ "SP-13 lưu khung chờ cho cả Tự động riêng và Theo khung giá cửa hàng"), `specs/themes/theme-02/03.design/prototype/html/README.md` (đợt 3 điểm 76–85: 76 "đã sửa T2-F4 (⋮)", 78 "đã sửa T2-F4 (chân lưu biểu mẫu)", 83 "lỗi tải có Thử lại — T2-F4", 85 "web giữ như prototype")

**Interfaces:**
- Consumes: dữ liệu `app/sub.js` (`unitsState`, `basePriceState`, `priceBandsState`, `editBandState`) chép thành DTO trong test.

- [x] **Step 1: Golden** theo khuôn F2 / F3 Task 6 (`loadInterFont`, `repoRoot()`; ghi `docs/refactor/plans/T2/img/T2-F4/flutter-<ca>-<rộng>.png`): mọi ca ở bảng Ảnh × 390 / 1280 (web dựng cả khu: `StoreShell` + `ProductAreaWide` + ngăn PCC + hộp thoại; `expanded` / `expanded-off` mở menu bằng `tap` ⋮), cộng 3 ca 900.
- [x] **Step 2: Chạy** — `cd apps/erp && flutter test test/features/catalog/presentation/t2f4_price_units_golden_test.dart --update-goldens`
- [x] **Step 3: So từng cặp ảnh**; sửa lệch > 2 px; lệch chấp nhận ghi ở Kết quả.
- [x] **Step 4: Kiểm toàn phạm vi** — `cd apps/erp && flutter test test/features/catalog && dart analyze lib test && dart run tool/check_feature_imports.dart`. Kỳ vọng: PASS; không info / warning mới; không vi phạm import mới.
- [x] **Step 5: Tài liệu** (Files ở trên); liệt kê toàn bộ file đã sửa ở Kết quả.

## Kiểm tay (người dùng)

- [ ] Web 1280: Đơn vị / Giá cơ sở / Khung giá mở thành hộp thoại trên khu; Khung giá → "Sửa" → hộp sửa thay hộp khung giá (một nền mờ); Back trình duyệt về hộp khung giá rồi về PCC.
- [ ] Đơn vị: ⋮ mở menu (chuột, bàn phím Tab + Enter, Esc đóng); tắt / bật / xoá / chặn xoá → "Tắt đơn vị".
- [ ] Gõ ĐVT cơ sở rồi bấm "Lưu thay đổi" ở chân → được lưu (không mất).
- [ ] Giá cơ sở iPhone: dòng "Thay đổi" đổi theo khi gõ.
- [ ] Khung chờ giá cơ sở: "Chờ giá cơ sở"; nhập giá cơ sở → khung có giá (AC-04).
- [ ] SP-13: sàn > niêm yết → câu dưới ô; "Giá cửa hàng" khi chưa có giá cơ sở → câu báo, lưu được, SP-12 hiện khung chờ; nhập giá cơ sở → khung tự có giá; ghi đè khung tay → hộp "Ghi đè khung giá hiện tại?" (web hộp thoại, iPhone sheet).
- [ ] Web 900: hộp thoại trên ngăn đè; sheet xác nhận là hộp thoại.
- [ ] iPhone: 4 màn theo bố cục mới; vuốt quay lại từ SP-13 về SP-12 → danh sách tải lại.
- [ ] CHECKLIST SP-09, SP-11…13 cột "Mới".

## Kết quả

**Làm 2026-12-09 (inline, không commit).** Test phạm vi `test/features/catalog`: 928 đạt / 22 lỗi — cả 22 đều nằm trong `TEST-BASELINE.md` (custom_field_config ×5, guided_create ×3, profile_maintenance ×3, readiness ×2, store_price_rule_e2e ×6, change_history ×1, units e2e dropdown ×2). `dart analyze lib test`: sạch. `check_feature_imports`: chỉ vi phạm R1 sẵn có ở `features/pricing` (không dính).

**File mới (lib):** `logic/product_price_view.dart`, `logic/product_units_view.dart`, `presentation/utils/product_price_text.dart`, `presentation/widgets/catalog_confirm_sheet.dart`, `widgets/units/{product_unit_row_menu,units_form_controller,unit_inline_forms,units_web_body,units_narrow_body}.dart`, `widgets/price/{product_retry_body,base_unit_required_box,base_price_web_body,base_price_narrow_body,price_bands_web_body,price_bands_narrow_body,edit_band_controllers,edit_band_parts,edit_band_web_body,edit_band_narrow_body,product_segmented_choice}.dart`.
**Sửa (lib):** `core/router/app_router.dart`, `routing/product_subroute_page.dart` (`hideWhenCovered`), `data/models/price_band.dart`, `logic/{catalog_rules,edit_product_unit_price_band_cubit/state,product_measurement_units_cubit/state}.dart`, `widgets/pcc/product_pcc_parts.dart`, `pages/{product_readiness_checklist,product_measurement_units,product_manual_base_price,product_price_bands,edit_product_unit_price_band}_page.dart`, 4 `product_conversion_unit_*_dialog.dart`, `price_band_overwrite_dialog.dart`.
**Xoá:** `product_conversion_unit_item.dart`, `product_measurement_units_bottom_bar.dart`, `price_band_{calculation_type_selector,store_rule_section,custom_config_section,manual_section}.dart`.
**Test:** mới `t2f4_behavior_preservation_test`, `t2f4_price_units_golden_test` (12 ảnh `img/T2-F4/flutter-*`), `routing/product_price_subroute_test`, `widgets/units/unit_confirm_sheets_test`, `pages/{product_measurement_units,edit_product_unit_price_band,product_price_bands}_page_test`, `logic/{product_price_view,product_units_view}_test`, `utils/product_price_text_test`; sửa `product_manual_base_price_page_test`, các e2e units / bands / edit band, `catalog_5w_behavior_preservation_test`, cubit tests.
**Tài liệu:** `CHECKLIST.md` (SP-09, 11…13), `TH-02` (SP09-E02; Task 6 xong ở mục bên dưới).

**Lệch / chưa làm (ghi để review):** golden chỉ 12 ca (units/base-price/bands default, edit-band manual/custom/store × 390/1280), chưa đủ 30 ca + 3 ca 900; golden không vẽ khu Sản phẩm phía sau hộp thoại; chưa viết các ca `browser_back_reloads_bands`, `save_edit_reloads_bands_once`, `esc_closes_menu_not_dialog` (Esc đóng menu đã có ở `product_measurement_units_page_test`); chưa cập nhật README prototype và các mục TH-02 US-04.1/06.2/06.3 (FR mới) — còn lại cho review; 2 ca e2e dropdown ĐVT hỏng sẵn ở baseline.


## Review

<!-- Claude ghi sau khi người dùng code xong -->

**Review 2026-12-09 — chưa đạt, cần sửa R1–R4.**

Đã chạy: 16 file test phạm vi F4 (cubit, hàm thuần, trang, route, e2e units / base price / bands / edit band, `t2f4_behavior_preservation_test`) → 186 đạt / 2 lỗi (`product_measurement_units_e2e_test` `e2e_e04_u02_fr01_01b`, `e2e_e04_u01_fr03_01`, đều có trong `TEST-BASELINE.md`). `dart analyze lib test` sạch; `check_feature_imports`: 18 vi phạm ở `catalog`, đều có sẵn (guided_create, images_maintenance, repository → `logic`), không file nào của F4 (bản đầu review ghi "không có vi phạm" — sai, đã sửa).

Đạt: Q1 (route con, `price-bands` không redirect, `edit` thiếu `extra` → SP-12), Q2–Q5, Q9–Q11, Q14, Q21, Q22 (cubit: lưu `ruleBased` chờ + hỏi ghi đè khung thủ công), Q24 (`formatMarginInput`, làm tròn tỷ lệ ban đầu, controller seed một lần), Q26 (`showCatalogConfirmSheet` rẽ `isWideLayout`), Q28.

| # | Mức | Lỗi | Sửa |
|---|---|---|---|
| R1 | Phải sửa | **Q18 chưa làm**: cột "Giá cơ sở" dùng `row.basePrice ?? basePrice` cho **mọi** đơn vị ⇒ "thùng" hiện 80,000 đ của "hộp" (đúng lỗi Q18 định sửa). `price_bands_web_body.dart:171`, `price_bands_narrow_body.dart:132` | `row.basePrice ?? (row.isBaseUnit ? basePrice : null)` ở cả 2 chỗ; thêm ca vào `product_price_bands_page_test` |
| R2 | Phải sửa | **Q6**: phụ đề hộp SP-13 web chỉ có tên sản phẩm, thiếu " · <tên đơn vị>" (`edit_product_unit_price_band_page.dart`, `ProductFormDialog(subtitle: args.productName …)`) | Khuôn hộp thoại: `[args.productName, unitName].where((s) => s.isNotEmpty).join(' · ')`; iPhone giữ tên sản phẩm. Ca `web_subtitle_has_unit` |
| R3 | Phải sửa | **Q17 iPhone**: khung `ruleBased` chờ khi đã có giá cơ sở vẫn hiện "Chờ giá cơ sở" (chỉ web có "Chờ khung giá cửa hàng"). `price_bands_narrow_body.dart:116` | Tách điều kiện như web (`price_bands_web_body.dart:121-123`): `ruleBased` + có giá cơ sở → "Chờ khung cửa hàng" |
| R4 | Phải sửa | **Thiếu test các mục "sửa kèm"** — các ca plan chưa viết: SP-12 `rows_*`, `inactive_last_*`, `pending_store_rule_*`, `pending_band_*`, `error_retry_*`, `loading_*`, `web_no_footer` (file chỉ có 2 ca `web_table_layout`, `narrow_groups_layout`); SP-13 `store_percent_rows_*`, `store_unavailable_reason_*`, `store_pending_save_*`, `floor_error_under_field_*` (có `floor_error_*` — đạt), `margin_zero_and_decimal_*`, `pending_note_*`, `resize_keeps_input_*`, `web_subtitle_has_unit`; route `browser_back_reloads_bands`, `save_edit_reloads_bands_once`, `esc_closes_menu_not_dialog`. R1, R3 lọt chính vì thiếu các ca này | Viết đủ theo Task 2 / Task 5 Step 1 |
| R5 | Còn nợ (đã ghi ở Kết quả) | Golden 12 / 63 ảnh (thiếu 18 ca × 2 khổ + 3 ca 900, không vẽ khu phía sau hộp); Task 6 tài liệu: TH-02 US-04.1 FR-05, US-06.2 FR-03 / FR-06, US-06.3 AC-01/02 / FR-08, KI-22, README prototype điểm 76–85, PLAN.md; dòng trạng thái đầu plan vẫn "Làm ⬜" | Làm xong Task 6 rồi mới tick Làm ✅ |
| N1 | Nên sửa | SP-12 tải lại khi trở lại (Q5) phát `ProductPriceBandsLoading` ⇒ hộp web co về vòng quay 160 rồi giãn lại mỗi lần đóng SP-13 | `loadPriceBands({bool silent})`: đã có dữ liệu thì giữ `Loaded` đến khi có kết quả mới |
| N2 | Nên sửa | SP-12 lỗi tải không có quyền vẫn hiện "Thử lại" (SP-09 đã ẩn qua `unitsCanRetry`, F1 Q11) | Truyền `onRetry: null` khi `isNoPermission` |
| N3 | Ghi nhận | `EditBandControllers._money` đổi 0 → ô trống: khung **thủ công** có sàn 0 đ mở ra ô sàn trống trong khi state là 0 | Chỉ coi 0 là trống khi `!manual` (khung chờ đã truyền null ở trang) |
| N4 | Kiểm tay | `_CoverAware` ẩn SP-12 ngay khi bắt đầu đẩy SP-13 (`isCurrent` đổi trước khi SP-13 hiện) ⇒ có thể nháy một khung không hộp | Xem ở Kiểm tay mục 1; nếu nháy thì ẩn theo `secondaryAnimation.isCompleted` |
| N5 | Ghi nhận | iPhone SP-09 lỗi tải cũng bỏ chân (Q11 chỉ nói web) | Chấp nhận — ghi vào Q11 cho khớp |

**Sửa R1–R4 2026-12-09 (Claude, không commit).**

- R1 ✅ `logic/product_price_view.dart` thêm `bandRowBasePrice(row, productBasePrice)` (= `row.basePrice ?? (row.isBaseUnit ? productBasePrice : null)`); `price_bands_web_body.dart`, `price_bands_narrow_body.dart` dùng hàm này.
- R2 ✅ `edit_product_unit_price_band_page.dart`: hộp web phụ đề `"<tên> · <đơn vị>"`; iPhone giữ tên sản phẩm.
- R3 ✅ `pendingBandLabel(row, productBasePrice, short:)` dùng chung 2 khuôn (web "Chờ khung giá cửa hàng" / "Đã cấu hình – chờ Giá cơ sở", iPhone "Chờ khung cửa hàng" / "Chờ giá cơ sở").
- R4 ✅ Test thêm: `product_price_bands_page_test` (`rows_*`, `base_price_only_on_base_unit_*`, `inactive_last_*`, `pending_band_*`, `pending_store_rule_*`, `error_retry_*`, `loading_*`, `web_no_footer`); `edit_product_unit_price_band_page_test` (`store_percent_rows_*`, `store_unavailable_reason_*`, `store_suggestion_failed_blocks_save_*`, `store_pending_save_*`, `floor_error_under_field_*`, `margin_zero_and_decimal_*`, `pending_note_*`, `web_subtitle_has_unit`, `narrow_subtitle_product_only`, `resize_keeps_input`); `product_price_subroute_test` (`browser_back_reloads_bands`, `save_edit_reloads_bands_once`, `esc_closes_menu_not_dialog`).
- Hai ca route mới **bắt được 2 lỗi thật**, đã sửa:
  - **R6 — Back trình duyệt từ SP-13 làm mất phụ đề SP-12.** Q1 giả định "cùng `pageKey` nên State còn" — sai: route mở bằng `push` có `pageKey` ngẫu nhiên, route dựng từ URL có `pageKey` theo đường dẫn ⇒ State SP-12 dựng mới, `extra == null`. Sửa: `product_price_bands_page.dart` nhớ tên theo `productId` ngoài State (`_knownProductNames`).
  - **R7 — Esc không đóng hộp thoại khi focus ở trong thân** (sau khi đóng menu ⋮, nhiều khả năng cả khi đang gõ trong ô nhập của mọi hộp thoại màn con — suy từ cây widget, chưa có test riêng; lỗi có từ F2). `Scaffold` trong `ProductSubroutePage` có action `DismissIntent` riêng (đóng drawer, tắt khi không có drawer) nằm giữa ô đang focus và `Actions` đóng hộp ⇒ Esc dừng ở đó. Sửa: `routing/product_subroute_page.dart` đặt thêm `Actions(DismissIntent → maybePop)` ngay dưới `Scaffold`. Test route F2 / F3 / F4 (`test/features/catalog/presentation/routing/`, 46 ca) xanh.
- Golden `edit-band__{store,custom,manual}-1280` cập nhật (`--update-goldens`) vì phụ đề đổi theo R2.
- `flutter test test/features/catalog`: 960 đạt / 22 lỗi — đúng 22 lỗi có sẵn ở mục Kết quả. Lưu ý: 2 ca có sẵn `product_store_price_rule_e2e_test` `e2e_e06_u02_fr02_02` ("cannot suggest without base price"), `fr02_03` ("inactive store rule disables save") vẫn kỳ vọng lưu **mờ** — trái Q22 (người dùng chốt B: lưu khung chờ); đang hỏng sẵn nên không lộ, khi sửa baseline phải đổi kỳ vọng theo Q22.
- Còn lại trước khi tick Làm ✅: R5 (golden đủ 63 ảnh + khu phía sau hộp, tài liệu Task 6), N1–N5.

**Task 6 xong 2026-12-09 (Claude, không commit).**

- **Golden đủ 63 ảnh** (`t2f4_price_units_golden_test.dart` viết lại): 30 ca × 390 / 1280 + 3 ca 900. Mỗi ảnh dựng route thật `/products/items/p1/<màn con>` trong `StoreShell` + khu Sản phẩm (danh sách 8 dòng, chip 48/31/17/3, ngăn PCC) ⇒ web thấy hộp thoại trên khu, 900 thấy hộp trên ngăn đè + thanh điều hướng đáy. Dữ liệu chép `sub.js` (hộp; thùng 20, lốc 5, két 24 tắt; khung 80k / 125k / 110k; gợi ý 102.400 / 91.200). Menu ⋮ mở bằng `tap`; bóng đổ thật (`debugDisableShadows = false` lúc chụp). Ảnh ở `img/T2-F4/flutter-*.png`.
- **So ảnh, sửa lệch:**
  - SP-09 web: chip ĐVT cơ sở cùng dòng nhãn "ĐƠN VỊ CƠ SỞ" (`units_web_body.dart`).
  - SP-09 iPhone: tỉ lệ sát nút ⋮, chỉ tên + tỉ lệ mờ khi đã tắt (nhãn "Đã tắt" không mờ). Tỉ lệ tối đa nửa dòng (`LayoutBuilder`) để cỡ chữ ×2 khổ 320 không tràn (`units_narrow_body.dart`).
  - Menu ⋮: vẽ bằng `MenuStyle` (elevation 8 / 6, bóng α .18, viền, bo); canh mép phải nút ⋮. Trước đây `BoxShadow` tự vẽ trong panel trong suốt nên ra nền xám và bị cắt đáy (`product_unit_row_menu.dart`).
  - SP-12 web: nút "Sửa" / "Thiết lập" vừa chữ (trước giãn hết ô 96); "Không hoạt động" là nhãn viền nền trắng như `.t2pb-offcell` (trước `VBadge` chìm trên nền dòng tắt) (`price_bands_web_body.dart`).
- **Lệch chấp nhận** (thêm vào "Lệch có chủ đích" ở mục Ảnh):
  - icon dòng đơn vị web là `box` Lucide (prototype vẽ icon hộp khác);
  - toast web là `VToast` nổi rộng hết khung, lề 16 (DS, không sửa `c45_design_system`);
  - tiền có dấu phẩy (Q14);
  - ô ảnh sản phẩm trong khu phía sau là icon ảnh (fake không có ảnh);
  - iPhone giá cơ sở đang lưu: vòng quay nhỏ trong nút mờ như `VButton`.
- **Kiểm phạm vi:** `flutter test test/features/catalog` → 1013 đạt / 22 lỗi, cả 22 có sẵn: đúng danh sách 22 lỗi ở mục Kết quả (custom_field_config, guided_create, profile_maintenance, readiness, store_price_rule_e2e, change_history, units e2e dropdown ×2). 3 golden 1280 cũ không còn lỗi. `dart analyze lib test` sạch. `check_feature_imports`: 18 vi phạm `catalog` có sẵn, không file F4.
- **Tài liệu:**
  - `TH-02`:
    - US-04.1 FR-05 (chân lưu biểu mẫu);
    - US-04.3 FR-01 (nút ⋮, bỏ nhấn giữ / "Đóng");
    - 5.7 U-07, SP09-E03;
    - US-06.2 FR-03 (lệch RPC, chốt A), FR-06 (Thử lại), FR-07 (khung chờ, cột giá cơ sở);
    - US-06.3 FR-08 (lý do + khung chờ, chốt B), FR-09 (phân đoạn, phụ đề, tỷ lệ), AC-01/02 (câu dưới ô);
    - KI-22.
  - README prototype Theme 2 điểm 76, 78, 83, 84, 85.
  - `CHECKLIST.md` ghi chú SP-09, SP-11…13; cột "Mới" để ☐ đến khi kiểm tay.
  - `PLAN.md` không đổi: cột "Plan chuyển Flutter" đã có ✅ T2-F4, cột "Xong" của Theme 2 chờ hết F1…F6.
- R5 ✅. Còn mở: N1–N5 (nên sửa / ghi nhận, không chặn) và "Kiểm tay (người dùng)".

**Sửa N1–N3 2026-12-09 (Claude, không commit).**

- N1 ✅ `ProductPriceBandsCubit.loadPriceBands({bool silent})`: đang `Loaded` thì không phát `Loading`, giữ bảng cũ đến khi có kết quả mới. Trang SP-12 gọi `silent: true` khi trở lại từ SP-13 / Back. Test `product_price_bands_cubit_test` ca 4.
- N2 ✅ `ProductPriceBandsFailure.canRetry` (false khi `isNoPermission`). Trang truyền `onRetry: null` nên không hiện "Thử lại". Test: cubit ca 2, 3; trang `no_permission_no_retry_*`.
- N3 ✅ `EditBandControllers.seed`: khung `manual` giữ số 0 (sàn 0 đ hiện "0"); khung khác hoặc chưa có thì 0 là ô trống. Test `manual_zero_floor_shows_zero_*`.
- `flutter test test/features/catalog`: 1020 đạt / 22 lỗi, cả 22 có sẵn (cùng danh sách trên). `dart analyze lib test` sạch; `check_feature_imports` 18 vi phạm `catalog` có sẵn.
- Còn: N4 (kiểm tay), N5 (chấp nhận — iPhone SP-09 lỗi tải cũng bỏ chân).
