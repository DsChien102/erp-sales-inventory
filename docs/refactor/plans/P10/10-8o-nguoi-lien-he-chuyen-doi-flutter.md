# 10-8o Người liên hệ + Chuyển thành tổ chức — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** PT-08 Người liên hệ, PT-09 Thêm / sửa người liên hệ, PT-10 Chọn từ cá nhân, PT-11 Chuyển thành tổ chức và các sheet / hộp thoại của chúng có bố cục iPhone và web đúng prototype Theme 3; đóng Theme 3 phần UI.

**Architecture:** Mỗi trang giữ cubit + điều hướng; bên trong `XNarrow` (← `*-mobile.js`) / `XWide` (← `*-web.js`). Web: người liên hệ là bảng có nút trên dòng; "Chọn từ cá nhân" là hộp thoại đè lên bảng (route `/partner/:id/contacts/select` giữ cho iPhone và gõ URL); form người liên hệ và chuyển đổi dùng khung "form + cột tóm tắt" của 10-8m.

**Tech Stack:** Flutter 3.44.8, flutter_bloc, go_router 17.5.0, `c45_design_system` 1.10.0.

**Spec:** bản thiết kế "10-8: Theme 3 về Flutter" duyệt trong chat 2026-11-27, phần chung ở [10-8l](10-8l-nen-danh-sach-doi-tac-flutter.md#thiết-kế-đã-duyệt-phần-chung-cho-10-8lo). Nguồn hình: `app/contacts-web.js`, `app/contacts-mobile.js`, `app/transform-web.js`, `app/transform-mobile.js`, `styles/detail-web.css` (wcn-, wsl-), `styles/form-web.css` (wcf-, wtf-, w2-), `styles/contacts-mobile.css`, `styles/transform-mobile.css`. **Làm sau 10-8l, 10-8m, 10-8n** (`PartnerTable`, `PartnerMenu`, `showPartnerDialog`, `PartnerLoadError`, `PartnerNarrowBar`, `PartnerWebCrumbHeader`, `PartnerFormGroup`, `PartnerFormFooter`, `PartnerFormWideLayout`, `PartnerFieldGrid`, `PartnerSaveSummary`, `showPartnerAlertDialog`, `showPartnerConsequenceDialog`).

## Global Constraints

- Chữ, câu lỗi, RPC, route giữ nguyên, trừ Quyết định. Giữ `Key('btn_add_contact_fab')`, `Key('wgt_contact_form')`, `Key('wgt_e01_u06_fr01_01')`, `Key('transform_app_bar_back')` và `Key` khác trong file được sửa (grep trước khi xoá). `Key` trong file bị xoá (Q15) chuyển theo bảng Q20.
- Nhánh hẹp / rộng của mọi sheet / hộp / menu trong plan rẽ bằng `isWideLayout(context)` (≥ 840), **không** dựa vào `showVAdaptiveSheet` (tự đổi sang hộp ở ≥ 1024) — nếu không, 840–1023 hiện sheet trên bố cục web.
- Route người liên hệ / chuyển đổi vẫn ngoài khung (web không thanh bên, như prototype).
- Màu / chữ / icon theo bảng token ở 10-8l. Không sửa `c45_design_system`.
- Chỉ chạy test liệt kê ở từng task; **không** chạy `flutter test` toàn app.

## Quyết định

| # | Quyết định | Lý do |
|---|---|---|
| Q1 | PT-08 iPhone "Danh bạ gọn": `PartnerNarrowBar('Người liên hệ', subtitle: tên tổ chức)`; bỏ "⋯" (**sửa README 56**) và khối tên tổ chức riêng; ô tìm; "N người liên hệ"; một khối kẻ mảnh, dòng avatar 36 \| tên + "Chính" / "Ngừng hoạt động" \| "vai trò · SĐT" \| email \| `›`; chạm dòng → sheet "Thao tác" hiện có; FAB khi đã tải. Trống / lỗi / không quyền giữ chữ + hình cũ (prototype giữ) | `contacts-mobile.js:9-29` |
| Q2 | PT-08 web: `PartnerWebCrumbHeader('‹ Hồ sơ KH & NCC', 'Người liên hệ', '<tên> · Tổ chức • <vai trò>', trailing: VButton '+ Thêm người liên hệ' mở `PartnerMenu` 2 mục)`; ô tìm 320 + "N người liên hệ"; `PartnerTable` Họ và tên (+ nhãn) \| Vai trò \| SĐT \| Email \| cột nút: "Chỉnh sửa liên hệ" (`edit3`), "Đặt làm chính" (`star`, chỉ khi `PartnerRules.canSetPrimary` — Q18, không thì chừa chỗ), "Gỡ khỏi tổ chức" (`trash2` đỏ), mỗi nút 32 có tooltip. Bấm dòng / Enter → `PartnerMenu` cuối dòng (cùng 3 mục, gạch trước "Gỡ") | `contacts-web.js:10-53` |
| Q3 | Đổi người liên hệ chính: iPhone giữ nội dung sheet nhưng **bỏ `VBottomSheet` tự bọc** (**sửa README 61**: sheet lồng sheet, hai tay kéo); web `showPartnerAlertDialog(star, success)` + hàng avatar cũ → mới, "Quay lại" \| "Xác nhận đổi" | `contacts-web.js:108-113` |
| Q4 | Gỡ người liên hệ: iPhone giữ sheet; web `showPartnerConsequenceDialog(danger, reason: false)` "Gỡ liên hệ" | `contacts-web.js:116-120` |
| Q5 | PT-09 iPhone: cùng khuôn form hồ sơ — `PartnerNarrowBar` + tên tổ chức; nhóm "Thông tin liên hệ" (Bắt buộc), "Trong tổ chức" (công tắc "Người liên hệ chính" / "Là người liên hệ chính cho tổ chức"), "Ghi chú" (Tùy chọn); `PartnerFormFooter` "Cần có để lưu: họ và tên, vai trò, SĐT chính" + "Hủy" \| "Lưu" (**sửa README 65**: bỏ chữ trên app bar). "Lưu" **luôn bấm được** (bấm khi thiếu → lỗi ở ô, như đặc tả) | `contacts-mobile.js:36-57` |
| Q6 | PT-09 web: `PartnerWebCrumbHeader('‹ Người liên hệ', …)` + `PartnerFormWideLayout`: thẻ lưới 2 cột (công tắc trong khung `wcf-prim` cả hàng, ghi chú cả hàng); cột phải `PartnerSaveSummary` (icon người + tên / "Người liên hệ mới" + vai trò hoặc tên tổ chức; 3 dòng ✓) + "Lưu" + "Hủy" | `contacts-web.js:58-82` |
| Q7 | **Sửa lỗi 66:** hiện các ô đã `enabled: !isSubmitting` (`partner_contact_form.dart`) nhưng "Lưu" trên app bar vẫn bấm được và không có vòng xoay. Sau sửa: đang lưu → "Lưu" quay vòng và tắt, "Hủy" tắt, các ô giữ tắt ở cả hai khung | README 66 |
| Q8 | Lỗi máy chủ form: web `VBanner(danger)` đầu cột; iPhone giữ hộp đỏ `t3-cformerr` (prototype giữ README 67). Thứ tự vai trò, chữ công tắc giữ (README 68) | Prototype giữ |
| Q9 | PT-10 iPhone: `PartnerNarrowBar('Chọn từ cá nhân', 'Thêm vào <tổ chức>')` (tên lấy từ `PartnerContactSelectArgs.organizationName`, Q16; không có — gõ URL — thì bỏ dòng phụ); ô tìm; "N cá nhân · đã chọn M"; khối kẻ mảnh, dòng avatar \| tên + "SĐT · email" \| ô tick **vuông** 22 bên phải (**sửa README 69**), dòng chọn nền `surfaceBrand`; chân dính "Hủy" \| "Chọn (M)" tắt khi 0 (`SafeArea`). Lỗi: ô tìm mờ, `PartnerLoadError(message, onRetry)` (thêm "Thử lại" — **sửa README 69** phần lỗi không có thử lại), chân chỉ "Hủy" | `contacts-mobile.js:64-84` |
| Q10 | PT-10 web: từ bảng PT-08, "Chọn từ cá nhân có sẵn" mở `showPartnerDialog(maxWidth: 560)` `PartnerContactSelectDialog` (thay `push` route khi `isWideLayout`); tiêu đề + tên tổ chức + Đóng; ô tìm; danh sách ô tick vuông bên trái; chân "**M** đã chọn" + "Hủy" \| "Chọn (M)". Danh sách bỏ người đã liên kết (`excludePersonPartnerIds`, TH-03 FR-01 PT-10) ở cả hộp lẫn trang. **Kết quả:** route giữ nguyên dạng trả về cũ (`List<Map>` có khoá `'personPartnerId'` — test giả lập route đang `pop` dạng này); `showPartnerContactSelect` đổi về `List<String>?` id cho cả hai nhánh (hộp trả id thẳng, nhánh route đọc map), hai chỗ gọi (`partner_contacts_page.dart`, `partner_detail_add_contact_flow.dart`) bỏ đoạn tự đọc map | `contacts-web.js:87-104` |
| Q11 | PT-11 iPhone: `PartnerNarrowBar(<tiêu đề theo bước>, subtitle: tên cá nhân)` (giữ `Key('transform_app_bar_back')`); thanh 3 đoạn + "**Bước n/3** · …" (bỏ vạch 96 × 4 giống tay kéo — **sửa README 71**); bước 1 nhóm "Thông tin tổ chức (mới)" (Bắt buộc, 7 ô dùng `VField` nhãn chuẩn — **sửa README 72** phần nhãn) + nhóm "Người liên hệ chính"; banner vàng khi thiếu; chân "Cần có để tiếp tục: …" + "Huỷ" \| "Tiếp". Bước 2: "Trước khi chuyển" → mũi tên → "Sau khi chuyển" (ô icon tòa nhà nền trắng viền brand) → "Người liên hệ chính" → banner info; chân "Quay lại" \| "Xác nhận" | `transform-mobile.js` |
| Q12 | PT-11 web: `PartnerWebCrumbHeader('‹ Hồ sơ KH & NCC', <tiêu đề>, '<tên> · Cá nhân • <vai trò>')` + thanh 3 bước ngang (số tròn / ✓, đoạn nối); bước 1 thẻ lưới 2 cột \| cột phải thẻ người liên hệ chính + `PartnerSaveSummary(title: 'Cần có để tiếp tục')` + "Tiếp →" / "Huỷ"; bước 2 thẻ Trước → Sau ngang (Sau nền `surfaceBrand`) + người liên hệ chính + banner info \| cột phải "Sẽ thay đổi" (cũ gạch → mới) + "Xác nhận" / "Quay lại" | `transform-web.js` |
| Q13 | **Sửa lỗi 74 cả hai khung:** đang chuyển không phủ lớp đen; thân mờ (`VOpacity.disabled`) + `IgnorePointer`; "Quay lại" tắt; nút chính quay vòng "Đang chuyển…". iPhone prototype đã sửa (`transform-mobile.js:67`). Web prototype còn lớp `t3-tsubmit` (đã đổi sang trắng 72% ở `form-web.css:141`, vẫn là lớp phủ che thân) — bỏ lớp phủ ở ca `transform__submitting` web, Task 1 | README 74 |
| Q14 | Hộp xác nhận chuyển đổi (`partner_transform_confirmation_dialog.dart`) và sheet bị chặn giữ như cũ (prototype giữ README 73, 75); "Huỷ" giữ chữ "uỷ"; bước 1 **vẫn không điền sẵn** SĐT / email của cá nhân (phần còn lại của README 72, prototype giữ) | Prototype giữ |
| Q15 | Xoá: `widgets/{partner_contacts_loaded_body,partner_contact_tile,partner_contact_select_list,partner_transform_stepper,partner_transform_field,partner_transform_preview_card}.dart` khi đã thay (grep); `Key` chuyển theo Q20 | Thay bằng narrow / wide |
| Q16 | **Sửa kèm (kiến trúc):** `PartnerContactSelectList` đang gọi `repository.search` thẳng trong widget (trái AGENTS.md "mọi lời gọi dữ liệu đi qua cubit"). Thêm `logic/partner_contact_select_cubit.dart` + `_state.dart`: tải (`PartnerType.person`, `active`, `limit 30`), tìm (debounce 300 ms ở widget), lọc `excludePersonPartnerIds`, chọn / bỏ chọn (giữ chọn đang có trong kết quả mới, như cũ), lỗi (`partnerErrorMessage`, câu cũ), `retry()`. Trang hẹp và hộp rộng cùng dùng cubit này. Route nhận `extra` là `PartnerContactSelectArgs({List<String> excludePersonPartnerIds, String? organizationName})`; vẫn chấp nhận `List<String>` cũ và `null` (gõ URL → loại trừ rỗng, máy chủ chặn trùng) | Kiến trúc đích; Q9 cần tên tổ chức mà route không có |
| Q17 | **Form người liên hệ — đưa trạng thái lên trang:** controller các ô (họ tên, SĐT, email, ghi chú), vai trò, công tắc chính và lỗi ô chuyển từ `PartnerContactForm` (StatefulWidget) lên `_PartnerContactFormPageState`; bỏ cơ chế `onFormCreated` + `setState` sau frame. Trang có `_submit()` (kiểm ô → lỗi dưới ô + cuộn / focus ô lỗi đầu, như 10-8m; đủ → gọi cubit). `PartnerContactFormNarrow/Wide` nhận một `PartnerContactFormFields` (controller + giá trị + lỗi + `onChanged`) và `onSave` / `onCancel`; cột tóm tắt web nghe controller (`Listenable.merge`) để tick ✓. `PartnerContactForm` còn lại chỉ là phần thân ô dùng chung cho hai khung (hoặc xoá nếu narrow / wide tự dựng — ghi ở Kết quả). Giữ `Key('input_contact_*')` trên các ô | Nút lưu nằm ở chân (hẹp) / cột phải (rộng), tóm tắt cần giá trị sống |
| Q18 | Điều kiện "Đặt làm chính" tách thành hàm thuần `PartnerRules.canSetPrimary(PartnerContactDto c) => !c.isPrimary && c.status == PartnerStatus.active` (`logic/partner_rules.dart`); sheet thao tác (hẹp) và nút ★ trên bảng (rộng) cùng dùng | Hiện điều kiện viết thẳng trong `partner_contact_action_sheet.dart` |
| Q19 | Thêm từ hồ sơ (`widgets/partner_detail_add_contact_flow.dart`) dùng `showPartnerContactSelect` như trang PT-08. Vòng `repository.addContact` trong luồng này (gọi repository từ presentation) **giữ**, ngoài phạm vi UI — ghi vào Kết quả để dọn ở việc sau | Cùng quy tắc rộng → hộp |
| Q20 | **Chuyển `Key` của file bị xoá:** `input_contact_search`, `list_contacts_view` → `PartnerContactsNarrow` / `PartnerContactsWide` (ô tìm, danh sách / bảng); `input_contact_select_search`, `btn_contact_select_submit` → `PartnerContactSelectNarrow` và `PartnerContactSelectDialog` (ô tìm, "Chọn (M)"); `transform_step_connector_1/2` → đoạn nối của `PartnerStepper` (web). iPhone không có đoạn nối: ca trong `partner_transform_step_one_view_test` kiểm đoạn nối chạy ở 1280; ở 390 thay bằng kiểm 3 đoạn `Key('transform_step_bar_1..3')` của `PartnerStepBars` | Test đang dùng các key này |

## Ảnh

Nguồn: `tools/proto-final/`, chép 2026-11-27. Chụp lại ở Task 1: `transform__submitting` web (Q13). Cột Flutter: golden `img/10-8o/flutter-<ca>-{390,1280}.png`.

| Ca | Proto 390 | Flutter 390 | Proto 1280 | Flutter 1280 |
|---|---|---|---|---|
| contacts__loaded | ![](img/10-8o/proto-contacts__loaded-390.png) | ![](img/10-8o/flutter-contacts__loaded-390.png) | ![](img/10-8o/proto-contacts__loaded-1280.png) | ![](img/10-8o/flutter-contacts__loaded-1280.png) |
| contacts__search | ![](img/10-8o/proto-contacts__search-390.png) | ![](img/10-8o/flutter-contacts__search-390.png) | ![](img/10-8o/proto-contacts__search-1280.png) | ![](img/10-8o/flutter-contacts__search-1280.png) |
| contacts__empty | ![](img/10-8o/proto-contacts__empty-390.png) | ![](img/10-8o/flutter-contacts__empty-390.png) | ![](img/10-8o/proto-contacts__empty-1280.png) | ![](img/10-8o/flutter-contacts__empty-1280.png) |
| contacts__loading | ![](img/10-8o/proto-contacts__loading-390.png) | ![](img/10-8o/flutter-contacts__loading-390.png) | ![](img/10-8o/proto-contacts__loading-1280.png) | ![](img/10-8o/flutter-contacts__loading-1280.png) |
| contacts__error | ![](img/10-8o/proto-contacts__error-390.png) | ![](img/10-8o/flutter-contacts__error-390.png) | ![](img/10-8o/proto-contacts__error-1280.png) | ![](img/10-8o/flutter-contacts__error-1280.png) |
| contacts__no-permission | ![](img/10-8o/proto-contacts__no-permission-390.png) | ![](img/10-8o/flutter-contacts__no-permission-390.png) | ![](img/10-8o/proto-contacts__no-permission-1280.png) | ![](img/10-8o/flutter-contacts__no-permission-1280.png) |
| contacts__toast-added | ![](img/10-8o/proto-contacts__toast-added-390.png) | ![](img/10-8o/flutter-contacts__toast-added-390.png) | ![](img/10-8o/proto-contacts__toast-added-1280.png) | ![](img/10-8o/flutter-contacts__toast-added-1280.png) |
| contact-sheet__add-method | ![](img/10-8o/proto-contact-sheet__add-method-390.png) | ![](img/10-8o/flutter-contact-sheet__add-method-390.png) | ![](img/10-8o/proto-contact-sheet__add-method-1280.png) | ![](img/10-8o/flutter-contact-sheet__add-method-1280.png) |
| contact-sheet__actions | ![](img/10-8o/proto-contact-sheet__actions-390.png) | ![](img/10-8o/flutter-contact-sheet__actions-390.png) | ![](img/10-8o/proto-contact-sheet__actions-1280.png) | ![](img/10-8o/flutter-contact-sheet__actions-1280.png) |
| contact-sheet__actions-primary | ![](img/10-8o/proto-contact-sheet__actions-primary-390.png) | ![](img/10-8o/flutter-contact-sheet__actions-primary-390.png) | ![](img/10-8o/proto-contact-sheet__actions-primary-1280.png) | ![](img/10-8o/flutter-contact-sheet__actions-primary-1280.png) |
| contact-sheet__change-primary | ![](img/10-8o/proto-contact-sheet__change-primary-390.png) | ![](img/10-8o/flutter-contact-sheet__change-primary-390.png) | ![](img/10-8o/proto-contact-sheet__change-primary-1280.png) | ![](img/10-8o/flutter-contact-sheet__change-primary-1280.png) |
| contact-sheet__remove | ![](img/10-8o/proto-contact-sheet__remove-390.png) | ![](img/10-8o/flutter-contact-sheet__remove-390.png) | ![](img/10-8o/proto-contact-sheet__remove-1280.png) | ![](img/10-8o/flutter-contact-sheet__remove-1280.png) |
| contact-form__new | ![](img/10-8o/proto-contact-form__new-390.png) | ![](img/10-8o/flutter-contact-form__new-390.png) | ![](img/10-8o/proto-contact-form__new-1280.png) | ![](img/10-8o/flutter-contact-form__new-1280.png) |
| contact-form__filled | ![](img/10-8o/proto-contact-form__filled-390.png) | ![](img/10-8o/flutter-contact-form__filled-390.png) | ![](img/10-8o/proto-contact-form__filled-1280.png) | ![](img/10-8o/flutter-contact-form__filled-1280.png) |
| contact-form__errors | ![](img/10-8o/proto-contact-form__errors-390.png) | ![](img/10-8o/flutter-contact-form__errors-390.png) | ![](img/10-8o/proto-contact-form__errors-1280.png) | ![](img/10-8o/flutter-contact-form__errors-1280.png) |
| contact-form__submitting | ![](img/10-8o/proto-contact-form__submitting-390.png) | ![](img/10-8o/flutter-contact-form__submitting-390.png) | ![](img/10-8o/proto-contact-form__submitting-1280.png) | ![](img/10-8o/flutter-contact-form__submitting-1280.png) |
| contact-form__server-error | ![](img/10-8o/proto-contact-form__server-error-390.png) | ![](img/10-8o/flutter-contact-form__server-error-390.png) | ![](img/10-8o/proto-contact-form__server-error-1280.png) | ![](img/10-8o/flutter-contact-form__server-error-1280.png) |
| contact-form__edit | ![](img/10-8o/proto-contact-form__edit-390.png) | ![](img/10-8o/flutter-contact-form__edit-390.png) | ![](img/10-8o/proto-contact-form__edit-1280.png) | ![](img/10-8o/flutter-contact-form__edit-1280.png) |
| contact-form__edit-loading | ![](img/10-8o/proto-contact-form__edit-loading-390.png) | ![](img/10-8o/flutter-contact-form__edit-loading-390.png) | ![](img/10-8o/proto-contact-form__edit-loading-1280.png) | ![](img/10-8o/flutter-contact-form__edit-loading-1280.png) |
| contact-select__loaded | ![](img/10-8o/proto-contact-select__loaded-390.png) | ![](img/10-8o/flutter-contact-select__loaded-390.png) | ![](img/10-8o/proto-contact-select__loaded-1280.png) | ![](img/10-8o/flutter-contact-select__loaded-1280.png) |
| contact-select__selected | ![](img/10-8o/proto-contact-select__selected-390.png) | ![](img/10-8o/flutter-contact-select__selected-390.png) | ![](img/10-8o/proto-contact-select__selected-1280.png) | ![](img/10-8o/flutter-contact-select__selected-1280.png) |
| contact-select__empty | ![](img/10-8o/proto-contact-select__empty-390.png) | ![](img/10-8o/flutter-contact-select__empty-390.png) | ![](img/10-8o/proto-contact-select__empty-1280.png) | ![](img/10-8o/flutter-contact-select__empty-1280.png) |
| contact-select__loading | ![](img/10-8o/proto-contact-select__loading-390.png) | ![](img/10-8o/flutter-contact-select__loading-390.png) | ![](img/10-8o/proto-contact-select__loading-1280.png) | ![](img/10-8o/flutter-contact-select__loading-1280.png) |
| contact-select__error | ![](img/10-8o/proto-contact-select__error-390.png) | ![](img/10-8o/flutter-contact-select__error-390.png) | ![](img/10-8o/proto-contact-select__error-1280.png) | ![](img/10-8o/flutter-contact-select__error-1280.png) |
| transform__step1 | ![](img/10-8o/proto-transform__step1-390.png) | ![](img/10-8o/flutter-transform__step1-390.png) | ![](img/10-8o/proto-transform__step1-1280.png) | ![](img/10-8o/flutter-transform__step1-1280.png) |
| transform__step1-errors | ![](img/10-8o/proto-transform__step1-errors-390.png) | ![](img/10-8o/flutter-transform__step1-errors-390.png) | ![](img/10-8o/proto-transform__step1-errors-1280.png) | ![](img/10-8o/flutter-transform__step1-errors-1280.png) |
| transform__step1-filled | ![](img/10-8o/proto-transform__step1-filled-390.png) | ![](img/10-8o/flutter-transform__step1-filled-390.png) | ![](img/10-8o/proto-transform__step1-filled-1280.png) | ![](img/10-8o/flutter-transform__step1-filled-1280.png) |
| transform__step1-duplicate | ![](img/10-8o/proto-transform__step1-duplicate-390.png) | ![](img/10-8o/flutter-transform__step1-duplicate-390.png) | ![](img/10-8o/proto-transform__step1-duplicate-1280.png) | ![](img/10-8o/flutter-transform__step1-duplicate-1280.png) |
| transform__step2 | ![](img/10-8o/proto-transform__step2-390.png) | ![](img/10-8o/flutter-transform__step2-390.png) | ![](img/10-8o/proto-transform__step2-1280.png) | ![](img/10-8o/flutter-transform__step2-1280.png) |
| transform__step2-error | ![](img/10-8o/proto-transform__step2-error-390.png) | ![](img/10-8o/flutter-transform__step2-error-390.png) | ![](img/10-8o/proto-transform__step2-error-1280.png) | ![](img/10-8o/flutter-transform__step2-error-1280.png) |
| transform__confirm | ![](img/10-8o/proto-transform__confirm-390.png) | ![](img/10-8o/flutter-transform__confirm-390.png) | ![](img/10-8o/proto-transform__confirm-1280.png) | ![](img/10-8o/flutter-transform__confirm-1280.png) |
| transform__submitting | ![](img/10-8o/proto-transform__submitting-390.png) | ![](img/10-8o/flutter-transform__submitting-390.png) | ![](img/10-8o/proto-transform__submitting-1280.png) | ![](img/10-8o/flutter-transform__submitting-1280.png) |
| transform__blocked-permission | ![](img/10-8o/proto-transform__blocked-permission-390.png) | ![](img/10-8o/flutter-transform__blocked-permission-390.png) | ![](img/10-8o/proto-transform__blocked-permission-1280.png) | ![](img/10-8o/flutter-transform__blocked-permission-1280.png) |
| transform__blocked-stale | ![](img/10-8o/proto-transform__blocked-stale-390.png) | ![](img/10-8o/flutter-transform__blocked-stale-390.png) | ![](img/10-8o/proto-transform__blocked-stale-1280.png) | ![](img/10-8o/flutter-transform__blocked-stale-1280.png) |

## Code prototype (chép nguyên văn, token thay bằng giá trị)

### iPhone

`app/contacts-mobile.js:1-84`

```js
// PT-08 Người liên hệ — bố cục iPhone "Danh bạ gọn" (người dùng chọn qua /impeccable live, 2026-11-27), cùng kiểu danh sách KH & NCC.
// Đầu trang: nút ‹ 44 + "Người liên hệ" + tên tổ chức (bỏ khối tên tổ chức riêng và nút "⋯" không làm gì). Ô tìm; "N người liên hệ";
// một khối trắng chung, kẻ mảnh lùi sau avatar; dòng: avatar 36 | tên + "Chính" / "Ngừng hoạt động" | "vai trò · SĐT" | email | chevron.
// Nút + nổi khi đã tải. Chữ lấy đúng contacts.js. CSS: styles/contacts-mobile.css (tiền tố mct-).
import { icon } from '../shared/icons.js';
import { button, centerLoading, esc, field, gap, initials, input, select, textArea } from './ds.js';
import { CONTACTS, ORG, PEOPLE, emptyArt, filterContacts } from './contacts.js';

const tag = (c) => (c.primary ? '<span class="mct-tag mct-tag--ok">Chính</span>' : '') + (c.inactive ? '<span class="mct-tag mct-tag--warn">Ngừng hoạt động</span>' : '');
const row = (c) => `<li><button type="button" class="mct-row"${c.inactive ? ' data-off' : ''}><span class="mct-av" aria-hidden="true">${esc(initials(c.name))}</span><span class="mct-t"><span class="mct-n"><b>${esc(c.name)}</b>${tag(c)}</span><small>${esc([c.role, c.phone].filter(Boolean).join(' · '))}</small>${c.email ? `<small>${esc(c.email)}</small>` : ''}</span>${icon('chevronRight')}</button></li>`;

export function contactsPageMobile(kind, { query = '' } = {}) {
  const head = `<header class="mct-bar"><button type="button" class="mct-back" aria-label="Quay lại">${icon('chevronLeft')}</button><div class="mct-titles"><h1>Người liên hệ</h1><p>${esc(ORG.name)}</p></div></header>`;
  let body;
  if (kind === 'loading') body = centerLoading({ material: true });
  else if (kind === 'error' || kind === 'no-permission') {
    const np = kind === 'no-permission';
    body = `<div class="t3-cerr"><i class="t3-cerr__icon">${icon('error')}</i>${gap(12)}<h2>${np ? 'Không có quyền quản lý người liên hệ' : 'Đã xảy ra lỗi'}</h2>${gap(8)}<p>${np ? 'Bạn không có quyền xem hoặc thay đổi người liên hệ của tổ chức này.' : 'Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại mạng.'}</p>${gap(16)}${button('Quay lại', { variant: 'secondary', fg: 'success' })}</div>`;
  } else if (kind === 'empty') {
    body = `<div class="t3-cempty">${emptyArt()}${gap(24)}<h2>Chưa có người liên hệ</h2>${gap(8)}<p>Thêm người liên hệ để liên kết làm việc<br>với tổ chức này.</p>${gap(16)}${button('Gợi ý thêm người liên hệ', { variant: 'secondary', fg: 'success' })}</div>`;
  } else {
    const list = filterContacts(CONTACTS, query);
    const clear = query ? `<button type="button" class="mct-clear" aria-label="Xóa tìm kiếm">${icon('close')}</button>` : '';
    body = `<div class="mct-scroll"><label class="mct-search">${icon('search')}<input type="search" value="${esc(query)}" placeholder="Tìm kiếm người liên hệ" aria-label="Tìm kiếm người liên hệ">${clear}</label>
      <p class="mct-count">${list.length} người liên hệ</p><ul class="mct-group">${list.map(row).join('')}</ul></div>`;
  }
  const showFab = !(kind === 'loading' || kind === 'error' || kind === 'no-permission');
  return `<div class="t3-page mct">${head}${body}${showFab ? `<button type="button" class="mct-fab" aria-label="Thêm người liên hệ">${icon('plus')}</button>` : ''}</div>`;
}

/**
 * PT-09 Thêm / sửa người liên hệ khổ iPhone (chọn qua /impeccable live 2026-11-27): cùng mẫu form hồ sơ (form-mobile.js, lớp mfm-).
 * Đầu trang ‹ + tiêu đề + tên tổ chức; thẻ "Thông tin liên hệ" (Bắt buộc), "Trong tổ chức" (công tắc liên hệ chính), "Ghi chú" (Tùy chọn);
 * chân dính: "Cần có để lưu: …" (chỉ mục còn thiếu) + "Hủy" | "Lưu". "Lưu" luôn bấm được như đặc tả (bấm khi thiếu → hiện lỗi ở ô).
 */
export function contactFormPageMobile(s) {
  const e = s.errors || {};
  const dis = s.submitting;
  const head = `<header class="mfm-bar"><button type="button" class="mfm-back" aria-label="Quay lại">${icon('chevronLeft')}</button><div class="mfm-titles"><h1>${s.edit ? 'Chỉnh sửa liên hệ' : 'Thêm người liên hệ'}</h1><p>${esc(ORG.name)}</p></div></header>`;
  if (s.loading) return `<div class="t3-page mfm">${head}<div class="t3-body">${centerLoading({ material: true })}</div></div>`;
  const grp = (t, tag, body) => `<section class="mfm-grp"><div class="mfm-gh"><h2>${t}</h2>${tag}</div><div class="mfm-card">${body}</div></section>`;
  const info = [
    field({ label: 'Họ và tên', required: true, error: e.name, control: input({ value: s.name, hint: 'Nhập họ và tên người liên hệ', invalid: !!e.name, disabled: dis }) }),
    field({ label: 'Vai trò liên hệ', required: true, error: e.role, control: select({ value: s.role, hint: 'Chọn vai trò' }).replace('class="t3-select', `class="t3-select${e.role ? ' is-invalid' : ''}${dis ? ' is-disabled' : ''}`) }),
    field({ label: 'SĐT chính', required: true, error: e.phone, control: input({ value: s.phone, hint: 'Nhập số điện thoại', invalid: !!e.phone, disabled: dis }) }),
    field({ label: 'Email', control: input({ value: s.email, hint: 'Nhập địa chỉ email', disabled: dis }) }),
  ].join('');
  const sw = `<div class="mcf-sw"><div><b>Người liên hệ chính</b><span>Là người liên hệ chính cho tổ chức</span></div><span class="t3-switch${s.primary ? ' is-on' : ''}${dis ? ' is-disabled' : ''}" role="switch" aria-checked="${!!s.primary}"><i></i></span></div>`;
  const note = field({ control: textArea({ value: s.note, hint: 'Nhập ghi chú liên quan', minLines: 2 }) });
  const miss = [!s.name.trim() && 'họ và tên', !s.role && 'vai trò', !s.phone.trim() && 'SĐT chính'].filter(Boolean);
  const need = miss.length ? `<p class="mfm-need">${icon('info')}<span>Cần có để lưu: ${esc(miss.join(', '))}</span></p>` : '';
  const err = s.serverError ? `<div class="t3-cformerr">${esc(s.serverError)}</div>` : '';
  return `<div class="t3-page mfm">${head}
    <div class="mfm-scroll">${err}${grp('Thông tin liên hệ', '<span class="mfm-tag is-req">Bắt buộc</span>', info)}${grp('Trong tổ chức', '', sw)}${grp('Ghi chú', '<span class="mfm-tag">Tùy chọn</span>', note)}</div>
    <footer class="mfm-foot">${need}<div class="mfm-btns">${button('Hủy', { variant: 'secondary', full: true })}${button('Lưu', { full: true })}</div></footer>
  </div>`;
}

/**
 * PT-10 Chọn từ cá nhân khổ iPhone (chọn qua /impeccable live 2026-11-27): đầu trang ‹ + tiêu đề + "Thêm vào <tổ chức>"; ô tìm;
 * "N cá nhân · đã chọn M"; một khối trắng kẻ mảnh, dòng: avatar | tên + "SĐT · email" | ô tick vuông (chọn nhiều — bản cũ ô tròn như radio);
 * dòng đã chọn nền brand. Chân dính "Hủy" | "Chọn (M)" (tắt khi chưa chọn), chừa vùng an toàn 34.
 */
export function selectPageMobile(kind) {
  const selected = kind === 'selected' ? [0, 3] : [];
  const head = `<header class="mct-bar"><button type="button" class="mct-back" aria-label="Quay lại">${icon('chevronLeft')}</button><div class="mct-titles"><h1>Chọn từ cá nhân</h1><p>Thêm vào ${esc(ORG.name)}</p></div></header>`;
  const q = kind === 'empty' ? 'Hoàng Yến' : '';
  const clear = q ? `<button type="button" class="mct-clear" aria-label="Xóa tìm kiếm">${icon('close')}</button>` : '';
  const search = `<label class="mct-search">${icon('search')}<input type="search" value="${esc(q)}" placeholder="Tìm kiếm tên, SĐT, email" aria-label="Tìm kiếm tên, SĐT, email">${clear}</label>`;
  let list;
  if (kind === 'loading') list = `<div class="mcs-center">${centerLoading({ material: true })}</div>`;
  // Lỗi (chọn qua /impeccable live 2026-11-27, cùng kiểu lỗi danh sách KH & NCC): ô tìm mờ, giữa màn vòng đỏ nhạt + câu lỗi + "Thử lại"; chân chỉ "Hủy".
  else if (kind === 'error') list = `<div class="mcs-err" role="alert"><span class="mcs-err__ic" aria-hidden="true">${icon('cloudOff')}</span><p>Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại mạng.</p>${button('Thử lại').replace('<span>', `${icon('rotate')}<span>`)}</div>`;
  else if (kind === 'empty') list = '<p class="mcs-msg">Không tìm thấy cá nhân nào.</p>';
  else {
    list = `<p class="mct-count">${PEOPLE.length} cá nhân · đã chọn ${selected.length}</p><ul class="mct-group mcs-group">${PEOPLE.map((p, i) => {
      const on = selected.includes(i);
      return `<li><button type="button" class="mcs-row${on ? ' is-on' : ''}" role="checkbox" aria-checked="${on}"><span class="mct-av" aria-hidden="true">${esc(initials(p.name))}</span><span class="mct-t"><b>${esc(p.name)}</b><small>${esc([p.phone, p.email].filter(Boolean).join(' · '))}</small></span><span class="mcs-box${on ? ' is-on' : ''}" aria-hidden="true">${on ? icon('check') : ''}</span></button></li>`;
    }).join('')}</ul>`;
  }
  const err = kind === 'error';
  return `<div class="t3-page mct">${head}<div class="mct-scroll mcs-scroll">${err ? `<div class="mcs-dim">${search}</div>` : search}${list}</div>
    <footer class="mcs-foot${err ? ' is-one' : ''}">${button('Hủy', { variant: 'secondary', full: true })}${err ? '' : button(`Chọn (${selected.length})`, { full: true, disabled: !selected.length })}</footer></div>`;
}
```

`styles/contacts-mobile.css:1-59`

```css
/* PT-08 Người liên hệ — iPhone "Danh bạ gọn" (app/contacts-mobile.js). Token Mosaic, tiền tố mct-. */
.mct { position: relative; background: #F6F8F9 /*surface-canvas*/; }
.mct button { font-family: inherit; cursor: pointer; }
.mct :focus-visible { outline: 2px solid #2F7A3A /*focus-ring*/; outline-offset: 2px; }
.mct h1, .mct p { margin: 0; }
.mct-bar { flex: 0 0 auto; display: flex; align-items: center; gap: 4px; min-height: 60px; padding: 4px 8px 4px 4px; background: #FFFFFF /*surface-default*/; border-bottom: 1px solid #E5E8EB /*border-default*/; }
.mct-titles { flex: 1; min-width: 0; }
.mct-bar h1 { font-size: 18px /*fs-h3*/; line-height: 26px; font-weight: 700; color: #0E1116 /*text-primary*/; }
.mct-bar p { overflow: hidden; text-overflow: ellipsis; white-space: nowrap; font-size: 12px /*fs-xs*/; line-height: 18px; font-weight: 600; color: #4A535E /*text-secondary*/; }
.mct-back { display: grid; place-items: center; width: 44px; height: 44px; padding: 0; border: 0; border-radius: 999px /*radius-pill*/; background: transparent; color: #0E1116 /*text-primary*/; font-size: 24px; }
.mct-scroll { flex: 1; min-height: 0; overflow-y: auto; padding: 12px 16px 88px; }
.mct-search { display: flex; align-items: center; gap: 6px; height: 44px; padding: 0 12px; border: 1px solid #868E98 /*border-input*/; border-radius: 8px /*radius-input*/; background: #FFFFFF /*surface-default*/; color: #4A535E /*text-secondary*/; font-size: 20px; }
.mct-search:focus-within { border-color: #2F7A3A /*action-primary-default*/; box-shadow: 0 0 0 3px #EBF4EE /*surface-success*/; }
.mct-search input { flex: 1; min-width: 0; padding: 0; border: 0; outline: 0; background: transparent; font: inherit; font-size: 14px /*fs-md*/; font-weight: 500; color: #0E1116 /*text-primary*/; }
.mct-search input::placeholder { color: #6B7480 /*text-muted*/; opacity: 1; }
.mct-search input::-webkit-search-cancel-button { display: none; }
.mct-clear { display: grid; place-items: center; width: 40px; height: 40px; margin-right: -12px; padding: 0; border: 0; border-radius: 999px /*radius-pill*/; background: transparent; color: #4A535E /*text-secondary*/; font-size: 18px; }
.mct-count { margin: 16px 4px 8px !important; font-size: 13px /*fs-sm*/; line-height: 20px; font-weight: 600; color: #4A535E /*text-secondary*/; }
.mct-group { margin: 0; padding: 0; list-style: none; overflow: hidden; border: 1px solid #D0D5DA /*border-strong*/; border-radius: 12px /*radius-card*/; background: #FFFFFF /*surface-default*/; }
.mct-group li { position: relative; }
.mct-group li + li::before { content: ""; position: absolute; top: 0; left: 62px; right: 0; border-top: 1px solid #E5E8EB /*border-default*/; }
.mct-row { display: flex; align-items: center; gap: 12px; width: 100%; padding: 12px 12px 12px 14px; border: 0; background: transparent; text-align: left; font-size: 20px; color: #6B7480 /*icon-secondary*/; }
.mct-row:active { background: #F8FAFB /*neutral-50*/; }
.mct-av { display: grid; place-items: center; flex: 0 0 36px; width: 36px; height: 36px; border-radius: 999px /*radius-pill*/; background: #EBF4EE /*surface-success*/; color: #2F7A3A /*action-primary-default*/; font-size: 13px; font-weight: 600; }
.mct-row[data-off] .mct-av { background: #F1F3F5 /*neutral-150*/; color: #4A535E /*text-secondary*/; }
.mct-t { flex: 1; min-width: 0; display: flex; flex-direction: column; gap: 2px; }
.mct-n { display: flex; align-items: center; flex-wrap: wrap; gap: 6px; }
.mct-t b { font-size: 14px /*fs-md*/; line-height: 20px; font-weight: 600; color: #0E1116 /*text-primary*/; }
.mct-row[data-off] b { color: #4A535E /*text-secondary*/; }
.mct-t small { font-size: 13px /*fs-sm*/; line-height: 18px; font-weight: 500; color: #4A535E /*text-secondary*/; }
.mct-tag { padding: 0 6px; border-radius: 999px /*radius-pill*/; font-size: 11px /*fs-label-sm*/; line-height: 16px; font-weight: 600; }
.mct-tag--ok { background: #EBF4EE /*surface-success*/; color: #2F7A3A /*text-success*/; }
.mct-tag--warn { background: #F9F1E2 /*surface-warning*/; color: #935A0A /*text-warning*/; }
.mct-fab { position: absolute; right: 16px; bottom: 50px; z-index: 5; display: grid; place-items: center; width: 56px; height: 56px; padding: 0; border: 0; border-radius: 999px /*radius-pill*/; background: #2F7A3A /*action-primary-default*/; color: #FFFFFF /*text-inverse*/; font-size: 28px; box-shadow: 0 4px 12px rgba(14,17,22,0.10) /*elevation-e2*/; }

/* PT-09 form người liên hệ (contactFormPageMobile; khung dùng lớp mfm- của form-mobile.css) */
.mcf-sw { display: flex; align-items: center; gap: 12px; min-height: 44px; }
.mcf-sw > div { flex: 1; display: flex; flex-direction: column; gap: 2px; }
.mcf-sw b { font-size: 14px /*fs-md*/; line-height: 20px; font-weight: 600; color: #0E1116 /*text-primary*/; }
.mcf-sw span { font-size: 13px /*fs-sm*/; line-height: 18px; font-weight: 500; color: #4A535E /*text-secondary*/; }

/* PT-10 Chọn từ cá nhân (selectPageMobile) */
.mcs-scroll { display: flex; flex-direction: column; padding-bottom: 16px; }
.mcs-group li + li::before { left: 0; }
.mcs-row { display: flex; align-items: center; gap: 12px; width: 100%; min-height: 60px; padding: 10px 14px; border: 0; background: transparent; text-align: left; }
.mcs-row.is-on { background: #EBF4EE /*surface-brand*/; }
.mcs-row .mct-t small { overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
.mcs-box { display: grid; place-items: center; flex: 0 0 22px; width: 22px; height: 22px; border: 1.5px solid #868E98 /*border-input*/; border-radius: 6px; background: #FFFFFF /*surface-default*/; color: #FFFFFF /*text-inverse*/; font-size: 14px; }
.mcs-box.is-on { border-color: #2F7A3A /*action-primary-default*/; background: #2F7A3A /*action-primary-default*/; }
.mcs-center { flex: 1; display: flex; }
.mcs-msg { flex: 1; display: grid; place-items: center; margin: 0; padding: 32px 16px; text-align: center; font-size: 14px /*fs-md*/; line-height: 22px; font-weight: 500; color: #4A535E /*text-secondary*/; }
.mcs-msg.is-danger { color: #B53232 /*text-danger*/; }
.mcs-foot { flex: 0 0 auto; display: grid; grid-template-columns: 1fr 1fr; gap: 12px; padding: 12px 16px 34px; background: #FFFFFF /*surface-default*/; border-top: 1px solid #E5E8EB /*border-default*/; }
.mcs-dim { opacity: 0.4 /*opacity-disabled*/; pointer-events: none; }
.mcs-err { flex: 1; display: flex; flex-direction: column; align-items: center; justify-content: center; gap: 16px; padding: 24px 24px 48px; text-align: center; }
.mcs-err__ic { display: grid; place-items: center; width: 72px; height: 72px; border-radius: 999px /*radius-pill*/; background: #F8ECEC /*surface-danger*/; color: #B53232 /*text-danger*/; font-size: 32px; }
.mcs-err p { max-width: 30ch; margin: 0; font-size: 14px /*fs-md*/; line-height: 22px; font-weight: 500; color: #4A535E /*text-secondary*/; }
.mcs-err .t3-btn .icon { font-size: 18px; }
.mcs-foot.is-one { grid-template-columns: 1fr; }
```

`app/transform-mobile.js:1-72`

```js
// PT-11 Chuyển thành tổ chức — bố cục iPhone "Cùng mẫu form hồ sơ" (người dùng chọn qua /impeccable live, 2026-11-27).
// Khung lớp mfm- (form-mobile.css): đầu trang ‹ + tiêu đề theo bước + tên cá nhân; thanh tiến độ 3 đoạn + "Bước N/3 · …";
// bước 1: thẻ "Thông tin tổ chức (mới)" (Bắt buộc, 7 ô) + thẻ "Người liên hệ chính"; bước 2: Trước → Sau + người liên hệ chính + banner giữ lịch sử.
// Chân dính: "Cần có để tiếp tục: …" (bước 1, chỉ ô còn thiếu) + "Huỷ" | "Tiếp" / "Quay lại" | "Xác nhận".
// Chữ, lỗi, điều kiện theo transform.js. CSS: styles/transform-mobile.css (tiền tố mtf-).
import { icon } from '../shared/icons.js';
import { banner, button, esc, field, initials, input, select } from './ds.js';
import { ORG_DRAFT, PERSON, blockedState, stepOneErrors, transformTitle } from './transform.js';

const EMPTY = { type: '', name: '', shortName: '', intlName: '', phone: '', email: '', taxCode: '' };
const grp = (t, tag, body, cls = '') => `<section class="mfm-grp"><div class="mfm-gh"><h2>${t}</h2>${tag}</div><div class="mfm-card ${cls}">${body}</div></section>`;
const tf = (label, value, hint, { req = false, err = null } = {}) => field({ label, required: req, error: err, control: input({ value, hint, invalid: !!err }) });
const person = (name, sub) => `<div class="mtf-person"><span class="mtf-av" aria-hidden="true">${esc(initials(name))}</span><div><b>${esc(name)}</b><small>${esc(sub)}</small></div></div>`;

function progress(step, label) {
  return `<div class="mtf-prog"><div class="mtf-bars" aria-hidden="true">${[1, 2, 3].map((n) => `<i class="${n <= step ? 'is-on' : ''}"></i>`).join('')}</div><p><b>Bước ${step}/3</b> · ${esc(label)}</p></div>`;
}

function stepOne(d, errors, showBanner) {
  const e = errors || {};
  const form = [
    field({ label: 'Loại tổ chức', required: true, error: e.type, control: select({ value: d.type, hint: 'Chọn loại tổ chức' }).replace('class="t3-select', `class="t3-select${e.type ? ' is-invalid' : ''}`) }),
    tf('Tên tổ chức', d.name, 'Nhập tên tổ chức', { req: true, err: e.name }),
    tf('Tên viết tắt', d.shortName, 'Nhập tên viết tắt'),
    tf('Tên quốc tế', d.intlName, 'Nhập tên quốc tế'),
    tf('SĐT tổ chức', d.phone, 'Nhập số điện thoại', { req: true, err: e.phone }),
    tf('Email tổ chức', d.email, 'Nhập email'),
    tf('MST', d.taxCode, 'Nhập MST (10 số, 12 số hoặc 10-3 số)'),
  ].join('');
  const contact = `<p class="mtf-note">Cá nhân hiện tại sẽ được lưu làm người liên hệ chính</p>${person(PERSON.name, PERSON.phone)}`;
  const miss = [!d.type && 'loại tổ chức', !d.name.trim() && 'tên tổ chức', !d.phone.trim() && 'SĐT tổ chức'].filter(Boolean);
  const need = miss.length ? `<p class="mfm-need">${icon('info')}<span>Cần có để tiếp tục: ${esc(miss.join(', '))}</span></p>` : '';
  return {
    progress: progress(1, 'Thông tin tổ chức'),
    body: `${grp('Thông tin tổ chức (mới)', '<span class="mfm-tag is-req">Bắt buộc</span>', form)}${grp('Người liên hệ chính', '', contact)}${showBanner ? banner('warning', 'Không thể chuyển đổi khi thiếu thông tin bắt buộc hoặc dữ liệu bị trùng.') : ''}`,
    foot: `${need}<div class="mfm-btns">${button('Huỷ', { variant: 'secondary', full: true })}${button('Tiếp', { full: true, disabled: showBanner })}</div>`,
  };
}

function stepTwo(d, error) {
  // Thẻ "Sau khi chuyển" (tổ chức): ô icon toà nhà nền trắng viền brand — chữ tắt xanh trên nền xanh nhạt bị chìm.
  const card = (name, sub, phone, cls = '') => `<div class="mtf-pcard ${cls}"><span class="mtf-av mtf-av--lg${cls ? ' mtf-av--org' : ''}" aria-hidden="true">${cls ? icon('building') : esc(initials(name))}</span><div><b>${esc(name)}</b><small>${esc(sub)}</small><strong>${esc(phone)}</strong></div></div>`;
  return {
    progress: progress(2, 'Xem trước'),
    body: `${error ? banner('warning', error) : ''}
      <section class="mfm-grp"><div class="mfm-gh"><h2>Trước khi chuyển</h2></div>${card(PERSON.name, `Cá nhân  •  ${PERSON.roles}`, PERSON.phone)}</section>
      <i class="mtf-arrow" aria-hidden="true">${icon('arrowDown')}</i>
      <section class="mfm-grp"><div class="mfm-gh"><h2>Sau khi chuyển</h2></div>${card(d.name, `Tổ chức  •  ${PERSON.roles}`, d.phone, 'is-after')}</section>
      <section class="mfm-grp"><div class="mfm-gh"><h2>Người liên hệ chính (từ hồ sơ cá nhân)</h2></div>${card(PERSON.name, 'Người liên hệ chính', PERSON.phone)}</section>
      ${banner('info', 'Lịch sử giao dịch và dữ liệu liên quan sẽ được giữ nguyên.')}`,
    foot: `<div class="mfm-btns">${button('Quay lại', { variant: 'secondary', full: true })}${button('Xác nhận', { full: true })}</div>`,
  };
}

export function transformPageMobile(state) {
  let step = 1; let blocked = null; let v;
  if (state === 'blocked-permission' || state === 'blocked-stale') blocked = state;
  else if (state === 'step1') v = stepOne(EMPTY, null, false);
  else if (state === 'step1-errors') v = stepOne({ ...EMPTY, phone: '0912 34' }, stepOneErrors({ ...EMPTY, phone: '0912 34' }), true);
  else if (state === 'step1-duplicate') v = stepOne(ORG_DRAFT, { phone: 'Số điện thoại đã tồn tại trên hồ sơ khác.' }, false);
  else if (state === 'step1-filled') v = stepOne(ORG_DRAFT, null, false);
  else { step = 2; v = stepTwo(ORG_DRAFT, state === 'step2-error' ? 'Không thể chuyển đổi hồ sơ. Vui lòng thử lại.' : null); }
  const head = `<header class="mfm-bar"><button type="button" class="mfm-back" aria-label="Quay lại">${icon('chevronLeft')}</button><div class="mfm-titles"><h1>${esc(transformTitle({ blocked, step }))}</h1><p>${esc(PERSON.name)}</p></div></header>`;
  if (blocked) return `<div class="t3-page mfm">${head}<div class="t3-form">${blockedState(blocked === 'blocked-permission' ? 'no-permission' : 'stale')}</div></div>`;
  // Đang chuyển (chọn qua /impeccable live 2026-11-27): không phủ đen cả màn; nội dung mờ, không bấm được; "Quay lại" tắt,
  // nút chính quay vòng "Đang chuyển…" (lệch đặc tả: lớp phủ textPrimary đặc che thân).
  if (state === 'submitting') {
    v.foot = `<div class="mfm-btns">${button('Quay lại', { variant: 'secondary', full: true, disabled: true })}${button('Đang chuyển…', { full: true, loading: true, cls: 'mtf-busy' })}</div>`;
    return `<div class="t3-page mfm">${head}${v.progress}<div class="mfm-scroll mtf-dim" aria-busy="true">${v.body}</div><footer class="mfm-foot">${v.foot}</footer></div>`;
  }
  return `<div class="t3-page mfm">${head}${v.progress}<div class="mfm-scroll">${v.body}</div><footer class="mfm-foot">${v.foot}</footer></div>`;
}
```

`styles/transform-mobile.css:1-25`

```css
/* PT-11 Chuyển thành tổ chức — iPhone (app/transform-mobile.js); khung dùng lớp mfm- của form-mobile.css. Tiền tố mtf-. */
.mtf-prog { flex: 0 0 auto; padding: 10px 16px 12px; background: #FFFFFF /*surface-default*/; border-bottom: 1px solid #E5E8EB /*border-default*/; }
.mtf-bars { display: grid; grid-template-columns: repeat(3, 1fr); gap: 4px; }
.mtf-bars i { height: 4px; border-radius: 2px; background: #E5E8EB /*border-default*/; }
.mtf-bars i.is-on { background: #2F7A3A /*action-primary-default*/; }
.mtf-prog p { margin: 8px 0 0; font-size: 13px /*fs-sm*/; line-height: 20px; font-weight: 500; color: #4A535E /*text-secondary*/; }
.mtf-prog b { font-weight: 700; color: #0E1116 /*text-primary*/; }
.mtf-note { margin: 0 0 -4px; font-size: 13px /*fs-sm*/; line-height: 20px; font-weight: 500; color: #4A535E /*text-secondary*/; }
.mtf-person { display: flex; align-items: center; gap: 12px; }
.mtf-person > div { display: flex; flex-direction: column; gap: 2px; }
.mtf-person b { font-size: 14px /*fs-md*/; line-height: 20px; font-weight: 600; color: #0E1116 /*text-primary*/; }
.mtf-person small { font-size: 13px /*fs-sm*/; line-height: 18px; font-weight: 500; color: #4A535E /*text-secondary*/; }
.mtf-av { display: grid; place-items: center; flex: 0 0 40px; width: 40px; height: 40px; border-radius: 999px /*radius-pill*/; background: #EBF4EE /*surface-success*/; color: #2F7A3A /*action-primary-default*/; font-size: 14px; font-weight: 600; }
.mtf-av--lg { flex-basis: 48px; width: 48px; height: 48px; font-size: 16px; }
.mtf-pcard { display: flex; align-items: center; gap: 12px; padding: 14px; border: 1px solid #D0D5DA /*border-strong*/; border-radius: 12px /*radius-card*/; background: #FFFFFF /*surface-default*/; }
.mtf-pcard.is-after { border-color: #BDD9C2 /*border-brand*/; background: #EBF4EE /*surface-brand*/; }
.mtf-pcard > div { min-width: 0; display: flex; flex-direction: column; gap: 2px; }
.mtf-pcard b { font-size: 14px /*fs-md*/; line-height: 20px; font-weight: 700; color: #0E1116 /*text-primary*/; }
.mtf-pcard small { font-size: 13px /*fs-sm*/; line-height: 18px; font-weight: 500; color: #4A535E /*text-secondary*/; white-space: pre; }
.mtf-pcard strong { font-size: 14px /*fs-md*/; line-height: 20px; font-weight: 600; color: #0E1116 /*text-primary*/; font-variant-numeric: tabular-nums; }
.mtf-arrow { display: grid; justify-items: center; margin: -12px 0; font-size: 20px; color: #6B7480 /*icon-secondary*/; }
/* Đang chuyển: nội dung mờ, nút chính quay vòng (giữ màu đầy, không mờ 40% như nút tắt) */
.mtf-dim { opacity: 0.6; pointer-events: none; }
.t3-btn.mtf-busy:disabled { opacity: 1; cursor: progress; }
.mtf-av--org { border-radius: 12px /*radius-icon-box*/; background: #FFFFFF /*surface-default*/; box-shadow: inset 0 0 0 1px #BDD9C2 /*border-brand*/; font-size: 22px; }
```


### Rule `t3.css` dùng chung mà code trên dùng (không có widget DS tương ứng)

`styles/t3.css:13-16`

```css
.t3-page { position: relative; flex: 1; min-height: 0; display: flex; flex-direction: column; background: #F6F8F9 /*surface-canvas*/; }
.t3-page button { font-family: inherit; }
.t3-page :focus-visible { outline: 2px solid #2F7A3A /*focus-ring*/; outline-offset: 2px; }
.t3-body { flex: 1; min-height: 0; display: flex; flex-direction: column; }
```

`styles/t3.css:20-20`

```css
.t3-gap { display: block; flex: 0 0 auto; }
```

`styles/t3.css:93-95`

```css
.t3-select { display: flex; align-items: center; width: 100%; height: 44px; padding: 0 0 0 16px /*space-4*/; border: 1px solid #868E98 /*border-input*/; border-radius: 8px /*radius-input*/; background: #FFFFFF /*surface-default*/; color: #6B7480 /*text-muted*/; font-size: 14px /*fs-md*/; line-height: 22px; font-weight: 500; text-align: left; cursor: pointer; }
.t3-select > span { flex: 1; min-width: 0; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
.t3-select.has-value { color: #0E1116 /*text-primary*/; }
```

`styles/t3.css:239-239`

```css
.t3-form { flex: 1; min-height: 0; display: flex; flex-direction: column; }
```

`styles/t3.css:463-466`

```css
.t3-rel { position: relative; }
.t3-small--b { font-weight: 700; }
.t3-select.is-invalid { border-color: #B53232 /*text-danger*/; }
.t3-select.is-disabled { border-color: #E5E8EB /*border-default*/; opacity: 0.4 /*opacity-disabled*/; }
```

`styles/t3.css:486-490`

```css
.t3-cempty { flex: 1; display: flex; flex-direction: column; align-items: center; justify-content: center; padding: 0 16px; text-align: center; }
.sh-app[data-device="iphone"] .t3-cempty { padding-bottom: 34px; }
.t3-cempty h2, .t3-cerr h2 { margin: 0; font-size: 18px /*fs-h3*/; line-height: 26px; font-weight: 700; color: #0E1116 /*text-primary*/; }
.t3-cerr h2 { font-weight: 600; }
.t3-cempty p, .t3-cerr p { margin: 0; font-size: 14px /*fs-md*/; line-height: 22px; font-weight: 500; color: #4A535E /*text-secondary*/; }
```

`styles/t3.css:497-498`

```css
.t3-cerr { flex: 1; display: flex; flex-direction: column; align-items: center; justify-content: center; padding: 0 16px; text-align: center; }
.t3-cerr__icon { display: grid; font-size: 48px; color: #B53232 /*text-danger*/; }
```

`styles/t3.css:516-516`

```css
.t3-cformerr { padding: 12px; border: 1px solid rgb(181 50 50 / .2); border-radius: 12px /*radius-card*/; background: rgb(181 50 50 / .05); font-size: 13px /*fs-sm*/; line-height: 20px; font-weight: 500; color: #B53232 /*text-danger*/; }
```

`styles/t3.css:522-526`

```css
.t3-switch { position: relative; flex: 0 0 52px; width: 52px; height: 32px; border-radius: 16px; background: #868E98 /*border-input*/; }
.t3-switch i { position: absolute; top: 8px; left: 8px; width: 16px; height: 16px; border-radius: 50%; background: #fff; }
.t3-switch.is-on { background: #2F7A3A /*action-primary-default*/; }
.t3-switch.is-on i { top: 4px; left: 24px; width: 24px; height: 24px; }
.t3-switch.is-disabled { opacity: .38; }
```

`styles/t3.css:535-535`

```css
.sh-app[data-device="iphone"][data-layout="bare"] .t3-form > .t3-dbar { padding-bottom: 50px; }   /* PT-10 ngoài khung: SafeArea 34 */
```

`styles/t3.css:571-571`

```css
.t3-tsubmit { position: absolute; inset: 0; z-index: 10; display: flex; background: #0E1116 /*text-primary*/; }
```


### Web

`app/contacts-web.js:1-120`

```js
// PT-08 Người liên hệ — bố cục web ≥ 1024 "Bảng" (người dùng chọn qua /impeccable live, 2026-11-27).
// Đầu trang: "‹ Hồ sơ KH & NCC" + "Người liên hệ" + tên tổ chức · "Tổ chức • KH & NCC" + nút chính "Thêm người liên hệ" (thay nút + nổi;
// bỏ "⋯" bấm không làm gì). Thân: ô tìm + "N người liên hệ"; bảng Họ và tên (+ Chính / Ngừng hoạt động) | Vai trò | SĐT | Email | nút
// Chỉnh sửa liên hệ / Đặt làm chính / Gỡ khỏi tổ chức trên từng dòng (thay sheet "Thao tác"). iPhone giữ contactsPage. CSS: styles/detail-web.css (wcn-).
import { icon } from '../shared/icons.js';
import { banner, button, centerLoading, esc, field, initials, input, select, textArea } from './ds.js';
import { alertDialogWeb, confirmDialogWeb } from './detail-web.js';
import { CONTACTS, ORG, PEOPLE, canSetPrimary, emptyArt, filterContacts } from './contacts.js';

const dash = '<span class="wcn-dash">—</span>';
const tags = (c) => `${c.primary ? '<span class="wcn-tag wcn-tag--ok">Chính</span>' : ''}${c.inactive ? '<span class="wcn-tag wcn-tag--warn">Ngừng hoạt động</span>' : ''}`;
const ib = (ic, label, cls = '') => `<button type="button" class="wcn-ib ${cls}" aria-label="${label}" title="${label}">${icon(ic)}</button>`;

/** "Thao tác" của một người liên hệ — menu thả xuống ở cuối dòng (thay sheet "Thao tác" + "Hủy"; chọn 2026-11-27). */
function rowMenu(c) {
  const mi = (ic, t, cls = '') => `<button type="button" role="menuitem" class="wd-mi ${cls}"><span class="wd-mi__ic">${icon(ic)}</span><span class="wd-mi__t"><b>${esc(t)}</b></span></button>`;
  return `<div class="wd-menu wcn-rowmenu" role="menu" aria-label="Thao tác">${mi('edit', 'Chỉnh sửa liên hệ')}${canSetPrimary(c) ? mi('star', 'Đặt làm chính') : ''}<hr>${mi('trash', 'Gỡ khỏi tổ chức', 'wd-mi--danger')}</div>`;
}

function row(c, menu = false) {
  const acts = `${ib('edit', 'Chỉnh sửa liên hệ')}${canSetPrimary(c) ? ib('star', 'Đặt làm chính') : '<span class="wcn-ib-gap"></span>'}${ib('trash', 'Gỡ khỏi tổ chức', 'is-danger')}${menu ? rowMenu(c) : ''}`;
  return `<tr${c.inactive ? ' data-off' : ''}${menu ? ' class="is-menu"' : ''}><td><span class="wcn-name"><span class="wcn-av">${esc(initials(c.name))}</span><b>${esc(c.name)}</b>${tags(c)}</span></td>
    <td>${c.role ? esc(c.role) : dash}</td><td class="wcn-mono">${c.phone ? esc(c.phone) : dash}</td><td>${c.email ? esc(c.email) : dash}</td><td class="wcn-acts"><span class="wd-menuwrap">${acts}</span></td></tr>`;
}

/** "Thêm người liên hệ" — menu thả xuống (chọn qua /impeccable live, 2026-11-27), thay sheet 2 thẻ + "Hủy". cls: căn trái/phải theo nút mở. */
export function addMethodMenu(cls = '') {
  const mi = (ic, t, d) => `<button type="button" role="menuitem" class="wd-mi"><span class="wd-mi__ic">${icon(ic)}</span><span class="wd-mi__t"><b>${esc(t)}</b><small>${esc(d)}</small></span></button>`;
  return `<div class="wd-menu ${cls}" role="menu" aria-label="Thêm người liên hệ">${mi('userPlus', 'Tạo người liên hệ mới', 'Nhập thông tin để tạo người liên hệ mới')}${mi('search', 'Chọn từ cá nhân có sẵn', 'Tìm kiếm và liên kết cá nhân đã có trong hệ thống')}</div>`;
}

export function contactsPageWeb(kind, { query = '', addMenu = false, menuRow = -1 } = {}) {
  const loaded = !['loading', 'error', 'no-permission'].includes(kind);
  const head = `<header class="wcn-head"><nav class="wcn-crumb"><button type="button">${icon('chevronLeft')}Hồ sơ KH &amp; NCC</button></nav>
    <div class="wcn-head__row"><div><h1>Người liên hệ</h1>${loaded ? `<p><b>${esc(ORG.name)}</b> · Tổ chức • ${esc(ORG.roles)}</p>` : ''}</div>
    ${loaded ? `<span class="wd-menuwrap">${button('Thêm người liên hệ', { cls: 'wcn-add', attrs: `aria-haspopup="menu" aria-expanded="${addMenu}"` }).replace('<span>', `${icon('plus')}<span>`)}${addMenu ? addMethodMenu() : ''}</span>` : ''}</div></header>`;
  let body;
  if (kind === 'loading') body = centerLoading({ material: true });
  else if (kind === 'error' || kind === 'no-permission') {
    const np = kind === 'no-permission';
    body = `<div class="t3-cerr"><i class="t3-cerr__icon">${icon('error')}</i><i class="t3-gap" style="height:12px"></i><h2>${np ? 'Không có quyền quản lý người liên hệ' : 'Đã xảy ra lỗi'}</h2><i class="t3-gap" style="height:8px"></i><p>${np ? 'Bạn không có quyền xem hoặc thay đổi người liên hệ của tổ chức này.' : 'Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại mạng.'}</p><i class="t3-gap" style="height:16px"></i>${button('Quay lại', { variant: 'secondary', fg: 'success' })}</div>`;
  } else if (kind === 'empty') {
    body = `<div class="wcn-scroll"><div class="wcn-wrap"><section class="wcn-card wcn-empty">${emptyArt()}<h2>Chưa có người liên hệ</h2><p>Thêm người liên hệ để liên kết làm việc<br>với tổ chức này.</p>${button('Gợi ý thêm người liên hệ', { variant: 'secondary', fg: 'success' })}</section></div></div>`;
  } else {
    const list = filterContacts(CONTACTS, query);
    const clear = query ? `<button type="button" class="wcn-clear" aria-label="Xóa từ khóa">${icon('close')}</button>` : '';
    body = `<div class="wcn-scroll"><div class="wcn-wrap">
      <div class="wcn-tool"><label class="wcn-search">${icon('search')}<input type="search" value="${esc(query)}" placeholder="Tìm kiếm người liên hệ" aria-label="Tìm kiếm người liên hệ">${clear}</label><span class="wcn-count">${list.length} người liên hệ</span></div>
      <section class="wcn-card"><table class="wcn-table"><thead><tr><th>Họ và tên</th><th>Vai trò</th><th>Số điện thoại</th><th>Email</th><th><span class="wcn-sr">Thao tác</span></th></tr></thead><tbody>${list.map((c) => row(c, CONTACTS.indexOf(c) === menuRow)).join('')}</tbody></table></section>
    </div></div>`;
  }
  return `<div class="t3-page wcn">${head}${body}</div>`;
}

// ---------------------------------------------------------------- PT-09 Thêm / sửa người liên hệ — "Form + cột tóm tắt" (chọn qua /impeccable live, 2026-11-27)
// Cùng mẫu PT-05 web (form-web.css, wfm-): đầu trang "‹ Người liên hệ" + tiêu đề + tên tổ chức; thẻ form ô 2 cột (công tắc
// "Người liên hệ chính" trong khung riêng, ghi chú cả hàng); cột phải "Cần có để lưu" (✓ khi đủ) + "Lưu" + "Hủy" (thay chữ trên app bar).
export function contactFormPageWeb(s) {
  const e = s.errors || {};
  const dis = !!s.submitting;
  const title = s.edit ? 'Chỉnh sửa liên hệ' : 'Thêm người liên hệ';
  const head = `<header class="wcn-head"><nav class="wcn-crumb"><button type="button">${icon('chevronLeft')}Người liên hệ</button></nav><h1>${title}</h1><p>${esc(ORG.name)}</p></header>`;
  if (s.loading) return `<div class="t3-page wcn">${head}${centerLoading({ material: true })}</div>`;
  const roleSel = select({ value: s.role, hint: 'Chọn vai trò' }).replace('class="t3-select', `class="t3-select${e.role ? ' is-invalid' : ''}${dis ? ' is-disabled' : ''}`);
  const prim = `<label class="wcf-prim"><span><b>Người liên hệ chính</b><small>Là người liên hệ chính cho tổ chức</small></span><span class="t3-switch${s.primary ? ' is-on' : ''}${dis ? ' is-disabled' : ''}" role="switch" aria-checked="${!!s.primary}"><i></i></span></label>`;
  const grid = `<div class="wfm-grid">
    ${field({ label: 'Họ và tên', required: true, error: e.name, control: input({ value: s.name, hint: 'Nhập họ và tên người liên hệ', invalid: !!e.name, disabled: dis }) })}
    ${field({ label: 'Vai trò liên hệ', required: true, error: e.role, control: roleSel })}
    ${field({ label: 'SĐT chính', required: true, error: e.phone, control: input({ value: s.phone, hint: 'Nhập số điện thoại', invalid: !!e.phone, disabled: dis }) })}
    ${field({ label: 'Email', control: input({ value: s.email, hint: 'Nhập địa chỉ email', disabled: dis }) })}
    <div class="wfm-wide">${prim}</div>
    <div class="wfm-wide">${field({ label: 'Ghi chú', control: textArea({ value: s.note, hint: 'Nhập ghi chú liên quan', minLines: 2 }) })}</div></div>`;
  const need = [['Họ và tên', !!s.name.trim()], ['Vai trò liên hệ', !!s.role], ['SĐT chính', !!s.phone.trim()]];
  const name = s.name.trim() || (s.edit ? 'Người liên hệ' : 'Người liên hệ mới');
  const side = `<aside class="wfm-side"><div class="wfm-sum">
    <div class="wfm-sum__who"><span class="wfm-av">${icon('user')}</span><div><b>${esc(name)}</b><small>${esc(s.role || ORG.name)}</small></div></div>
    <h3>Cần có để lưu</h3><ul class="wfm-check">${need.map(([l, ok]) => `<li class="${ok ? 'is-ok' : ''}"><i>${ok ? icon('check') : ''}</i>${esc(l)}</li>`).join('')}</ul>
    <div class="wfm-sum__acts">${button('Lưu', { full: true, loading: dis })}${button('Hủy', { variant: 'tertiary', full: true, disabled: dis })}</div></div></aside>`;
  const err = s.serverError ? banner('error', s.serverError) : '';
  return `<div class="t3-page wcn">${head}<div class="t3-body wfm"><div class="wfm-scroll"><div class="wfm-cols">
    <div class="wfm-stack">${err}<section class="wfm-card">${grid}</section></div>${side}</div></div></div></div>`;
}

// ---------------------------------------------------------------- PT-10 Chọn từ cá nhân — hộp thoại đè trên bảng Người liên hệ (chọn qua /impeccable live, 2026-11-27)
// Hộp 560: tiêu đề + tên tổ chức + nút Đóng; ô tìm; danh sách ô tick vuông (chọn nhiều — thay vòng tròn giống radio); dòng chọn nền xanh nhạt;
// chân "N đã chọn" + "Hủy" | "Chọn (N)". Đang tải / trống / lỗi nằm trong vùng danh sách. iPhone giữ selectPage (contacts.js).
export function selectDialogWeb(kind) {
  const sel = kind === 'selected' ? [0, 3] : [];
  const cb = (on) => `<span class="wsl-cb${on ? ' is-on' : ''}" aria-hidden="true">${on ? icon('check') : ''}</span>`;
  let list;
  if (kind === 'loading') list = `<div class="wsl-state">${centerLoading({ material: true })}</div>`;
  else if (kind === 'error') list = '<div class="wsl-state"><p class="wsl-msg is-danger">Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại mạng.</p></div>';
  else if (kind === 'empty') list = '<div class="wsl-state"><p class="wsl-msg">Không tìm thấy cá nhân nào.</p></div>';
  else {
    list = `<ul class="wsl-list">${PEOPLE.map((p, i) => `<li><button type="button" role="checkbox" aria-checked="${sel.includes(i)}" class="wsl-li${sel.includes(i) ? ' is-sel' : ''}">${cb(sel.includes(i))}<span class="wcn-av">${esc(initials(p.name))}</span><span class="wsl-li__t"><b>${esc(p.name)}</b><small>${[p.phone && `<span class="wcn-mono">${esc(p.phone)}</span>`, p.email && esc(p.email)].filter(Boolean).join(' · ')}</small></span></button></li>`).join('')}</ul>`;
  }
  const q = kind === 'empty' ? 'Hoàng Yến' : '';
  return `<div class="sh-scrim sh-scrim--dialog"><section class="t3-dialog wsl" role="dialog" aria-modal="true" aria-label="Chọn từ cá nhân">
    <header class="wsl-head"><div><h2>Chọn từ cá nhân</h2><p>${esc(ORG.name)}</p></div><button type="button" class="wpc-x" aria-label="Đóng">${icon('close')}</button></header>
    <div class="wsl-search"><label class="wcn-search">${icon('search')}<input type="search" value="${esc(q)}" placeholder="Tìm kiếm tên, SĐT, email" aria-label="Tìm kiếm tên, SĐT, email"></label></div>
    ${list}
    <footer class="wsl-foot"><span class="wsl-n"><b>${sel.length}</b> đã chọn</span>${button('Hủy', { variant: 'secondary' })}${button(`Chọn (${sel.length})`, { disabled: !sel.length })}</footer>
  </section></div>`;
}

// ---------------------------------------------------------------- Hộp xác nhận của người liên hệ (web)
/** "Đổi người liên hệ chính?" — mẫu cảnh báo canh trái + hàng avatar cũ → mới. */
export const changePrimaryDialogWeb = (from, to) => alertDialogWeb({
  ic: 'star', tone: 'success', title: 'Đổi người liên hệ chính?',
  desc: `<p>${esc(from)} hiện đang là người liên hệ chính. Nếu tiếp tục, ${esc(to)} sẽ trở thành người liên hệ chính mới.</p>
    <div class="wcn-swap"><span><span class="wcn-av">${esc(initials(from))}</span>${esc(from)}</span>${icon('arrowRight')}<span><span class="wcn-av">${esc(initials(to))}</span><b>${esc(to)}</b></span></div>`,
  actions: `${button('Quay lại', { variant: 'secondary' })}${button('Xác nhận đổi')}`,
});

/** "Gỡ người liên hệ?" — mẫu liệt kê hệ quả (như Ngừng hoạt động / Xóa hồ sơ), không có ô lý do. */
export const removeContactDialogWeb = () => confirmDialogWeb({
  title: 'Gỡ người liên hệ?',
  items: [['del', 'userX', 'Người này sẽ được gỡ khỏi danh sách liên hệ của tổ chức.'], ['keep', 'check', 'Hồ sơ cá nhân không bị xóa khỏi hệ thống.']],
  confirm: 'Gỡ liên hệ', tone: 'danger', reason: false,
});
```

`styles/detail-web.css:152-230`

```css
/* ---------- PT-08 Người liên hệ — bảng (app/contacts-web.js) */
.wcn { background: #F6F8F9 /*surface-canvas*/; color: #0E1116 /*text-primary*/; font-size: 14px; line-height: 22px; font-weight: 500; font-feature-settings: 'tnum'; }
.wcn button { font-family: inherit; }
.wcn .icon { width: 1em; height: 1em; flex: 0 0 auto; }
.wcn :focus-visible { outline: 2px solid #2F7A3A /*focus-ring*/; outline-offset: 2px; }
.wcn-mono { font-family: "JetBrains Mono",ui-monospace,SFMono-Regular,Menlo,monospace /*font-mono*/; font-size: 13px; }
.wcn-dash { color: #6B7480 /*text-muted*/; }
.wcn-sr { position: absolute; width: 1px; height: 1px; overflow: hidden; clip: rect(0 0 0 0); }
.wcn-head { flex: 0 0 auto; padding: 12px 32px 16px; background: #FFFFFF /*surface-default*/; border-bottom: 1px solid #E5E8EB /*border-default*/; }
.wcn-crumb button { display: inline-flex; align-items: center; gap: 2px; margin: 0 0 8px -6px; padding: 2px 6px; border: 0; border-radius: 6px; background: transparent; color: #26612F /*text-brand*/; font-size: 13px; font-weight: 600; cursor: pointer; }
.wcn-crumb button:hover { background: #EBF4EE /*surface-success*/; }
.wcn-head__row { display: flex; align-items: flex-end; justify-content: space-between; gap: 16px; }
.wcn-head h1 { margin: 0; font-size: 22px; line-height: 32px; font-weight: 700; letter-spacing: -0.3px; }
.wcn-head p { margin: 0; font-size: 13px; color: #4A535E /*text-secondary*/; }
.wcn-head p b { color: #0E1116 /*text-primary*/; font-weight: 600; }
.wcn-add { height: 40px; }
.wcn-add .icon { font-size: 16px; }
.wcn-scroll { flex: 1; min-height: 0; overflow: auto; }
.wcn-wrap { max-width: 1120px; margin: 0 auto; padding: 20px 32px 32px; display: flex; flex-direction: column; gap: 16px; }
.wcn-tool { display: flex; align-items: center; gap: 16px; }
.wcn-search { display: flex; align-items: center; gap: 8px; flex: 0 1 340px; height: 40px; padding: 0 8px 0 12px; border: 1px solid #868E98 /*border-input*/; border-radius: 8px /*radius-input*/; background: #FFFFFF /*surface-default*/; color: #4A535E /*text-secondary*/; font-size: 18px; }
.wcn-search:focus-within { border-color: #2F7A3A /*action-primary-default*/; box-shadow: 0 0 0 3px #EBF4EE /*surface-success*/; }
.wcn-search input { flex: 1; min-width: 0; padding: 0; border: 0; outline: 0; background: transparent; font: inherit; font-size: 14px; color: #0E1116 /*text-primary*/; caret-color: #2F7A3A /*action-primary-default*/; }
.wcn-search input::placeholder { color: #6B7480 /*text-muted*/; opacity: 1; }
.wcn-search input::-webkit-search-cancel-button { display: none; }
.wcn-clear { display: grid; place-items: center; width: 28px; height: 28px; padding: 0; border: 0; border-radius: 50%; background: transparent; color: #4A535E /*text-secondary*/; font-size: 16px; cursor: pointer; }
.wcn-clear:hover { background: #E5E8EB /*surface-subtle*/; }
.wcn-count { font-size: 13px; color: #4A535E /*text-secondary*/; }
.wcn-card { border: 1px solid #D0D5DA /*border-strong*/; border-radius: 12px /*radius-card*/; background: #FFFFFF /*surface-default*/; }
.wcn-av { display: grid; place-items: center; width: 32px; height: 32px; flex: 0 0 auto; border-radius: 50%; background: #EBF4EE /*surface-success*/; color: #26612F /*text-brand*/; font-size: 12px; font-weight: 700; }
.wcn-tag { padding: 0 8px; border-radius: 999px /*radius-pill*/; font-size: 11px; line-height: 20px; font-weight: 600; white-space: nowrap; }
.wcn-tag--ok { background: #EBF4EE /*surface-brand*/; color: #26612F /*text-brand*/; }
.wcn-tag--warn { background: #F9F1E2 /*surface-warning*/; color: #935A0A /*text-warning*/; }
.wcn-table { width: 100%; border-collapse: collapse; }
.wcn-table th { height: 40px; padding: 0 16px; background: #F8FAFB /*neutral-50*/; border-bottom: 1px solid #E5E8EB /*border-default*/; text-align: left; font-size: 12px; font-weight: 600; color: #4A535E /*text-secondary*/; }
.wcn-table th:first-child { border-radius: 12px 0 0 0; } .wcn-table th:last-child { width: 128px; border-radius: 0 12px 0 0; }
.wcn-table td { height: 56px; padding: 0 16px; border-bottom: 1px solid #E5E8EB /*border-default*/; }
.wcn-table tbody tr:last-child td { border-bottom: 0; }
.wcn-table tbody tr:hover { background: #F8FAFB /*neutral-50*/; }
.wcn-table tr[data-off] b { color: #4A535E /*text-secondary*/; }
.wcn-name { display: flex; align-items: center; gap: 10px; }
.wcn-name b { font-weight: 600; }
.wcn-acts { text-align: right; white-space: nowrap; }
.wcn-ib { display: inline-grid; place-items: center; width: 32px; height: 32px; padding: 0; border: 0; border-radius: 8px /*radius-button*/; background: transparent; color: #4A535E /*text-secondary*/; font-size: 16px; vertical-align: middle; cursor: pointer; }
.wcn-ib:hover { background: #E5E8EB /*surface-subtle*/; color: #0E1116 /*text-primary*/; }
.wcn-ib.is-danger:hover { background: #F8ECEC /*surface-danger*/; color: #B53232 /*text-danger*/; }
.wcn-ib-gap { display: inline-block; width: 32px; }
.wcn-empty { display: flex; flex-direction: column; align-items: center; gap: 8px; padding: 48px 24px; text-align: center; }
.wcn-empty h2 { margin: 16px 0 0; font-size: 18px; line-height: 26px; font-weight: 700; }
.wcn-empty p { margin: 0 0 8px; color: #4A535E /*text-secondary*/; }

/* ---------- PT-10 Chọn từ cá nhân — hộp thoại (selectDialogWeb) */
.wsl { max-width: 560px; height: 560px; overflow: hidden; color: #0E1116 /*text-primary*/; font-size: 14px; line-height: 22px; font-weight: 500; }
.wsl button { font-family: inherit; }
.wsl .icon { width: 1em; height: 1em; flex: 0 0 auto; }
.wsl :focus-visible { outline: 2px solid #2F7A3A /*focus-ring*/; outline-offset: 2px; }
.wsl-head { flex: 0 0 auto; display: flex; align-items: flex-start; gap: 12px; padding: 18px 12px 8px 24px; }
.wsl-head > div { flex: 1; }
.wsl-head h2 { margin: 0; font-size: 18px; line-height: 26px; font-weight: 700; letter-spacing: -0.2px; }
.wsl-head p { margin: 0; font-size: 13px; color: #4A535E /*text-secondary*/; }
.wsl-search { flex: 0 0 auto; padding: 4px 24px 8px; }
.wsl-search .wcn-search { flex: none; }
.wsl-list { flex: 1; min-height: 0; list-style: none; margin: 0; padding: 4px 12px 8px; overflow: auto; }
.wsl-li { display: flex; align-items: center; gap: 12px; width: 100%; padding: 10px 12px; border: 0; border-radius: 8px /*radius-button*/; background: transparent; color: inherit; text-align: left; cursor: pointer; }
.wsl-li:hover { background: #F8FAFB /*neutral-50*/; }
.wsl-li.is-sel { background: #EBF4EE /*surface-brand*/; }
.wsl-li__t { flex: 1; min-width: 0; display: flex; flex-direction: column; }
.wsl-li__t b { font-weight: 600; }
.wsl-li__t small { font-size: 12px; line-height: 18px; color: #4A535E /*text-secondary*/; }
.wsl-cb { display: inline-grid; place-items: center; width: 18px; height: 18px; flex: 0 0 auto; border: 1.5px solid #868E98 /*border-input*/; border-radius: 4px /*radius-1*/; background: #FFFFFF /*surface-default*/; color: #FFFFFF /*text-inverse*/; font-size: 12px; box-sizing: border-box; }
.wsl-cb.is-on { border-color: #2F7A3A /*action-primary-default*/; background: #2F7A3A /*action-primary-default*/; }
.wsl-state { flex: 1; min-height: 0; display: grid; place-items: center; padding: 24px; }
.wsl-msg { margin: 0; text-align: center; color: #4A535E /*text-secondary*/; }
.wsl-msg.is-danger { color: #B53232 /*text-danger*/; }
.wsl-foot { flex: 0 0 auto; display: flex; align-items: center; gap: 8px; padding: 12px 24px; border-top: 1px solid #E5E8EB /*border-default*/; }
.wsl-foot .t3-btn { height: 40px; }
.wsl-n { flex: 1; font-size: 13px; color: #4A535E /*text-secondary*/; }
.wsl-n b { color: #0E1116 /*text-primary*/; }

```

`styles/detail-web.css:249-257`

```css

/* PT-08 menu "Thao tác" cuối dòng + hàng đổi người liên hệ chính */
.wcn-table tr.is-menu { background: #F8FAFB /*neutral-50*/; }
.wcn-rowmenu { width: 240px; text-align: left; }
.wcn-rowmenu .wd-mi { align-items: center; padding: 8px 12px; }
.wcn-swap { display: flex; align-items: center; gap: 10px; margin-top: 12px; padding: 10px 12px; border-radius: 8px /*radius-button*/; background: #F8FAFB /*neutral-50*/; font-size: 13px; color: #4A535E /*text-secondary*/; }
.wcn-swap > span { display: inline-flex; align-items: center; gap: 8px; }
.wcn-swap b { color: #0E1116 /*text-primary*/; font-weight: 600; }
.wcn-swap > .icon { color: #2F7A3A /*action-primary-default*/; }
```

`app/transform-web.js:1-64`

```js
// PT-11 Chuyển thành tổ chức — bố cục web ≥ 1024 "Form + cột phải" (người dùng chọn qua /impeccable live, 2026-11-27).
// Cùng mẫu PT-05 / PT-09 web (form-web.css): đầu trang "‹ Hồ sơ KH & NCC" + tiêu đề theo bước + "Tên · Cá nhân • Vai trò"; thanh 3 bước ngang.
// Bước 1: thẻ form 2 cột | cột phải = thẻ người liên hệ chính + "Cần có để tiếp tục" (✓) + "Tiếp" / "Huỷ".
// Bước 2: thẻ xem trước Trước → Sau + người liên hệ chính + banner | cột phải = "Xác nhận" / "Quay lại". iPhone giữ transformPage.
import { icon } from '../shared/icons.js';
import { banner, button, centerLoading, esc, field, initials, input, select } from './ds.js';
import { ORG_DRAFT, PERSON, blockedState, stepOneErrors, transformTitle } from './transform.js';

const av = (n, s = 44) => `<span class="wtf-av" style="width:${s}px;height:${s}px">${esc(initials(n))}</span>`;

function steps(cur) {
  const li = (n, l) => `<li class="${n < cur ? 'is-done' : n === cur ? 'is-on' : ''}"><span>${n < cur ? icon('check') : n}</span>${esc(l)}</li>`;
  return `<div class="wtf-stepbar"><ol class="wtf-steps">${li(1, 'Thông tin tổ chức')}<li class="wtf-steps__line" aria-hidden="true"></li>${li(2, 'Xem trước')}<li class="wtf-steps__line" aria-hidden="true"></li>${li(3, 'Xác nhận')}</ol></div>`;
}

const head = (title) => `<header class="wtf-head"><nav class="wcn-crumb"><button type="button">${icon('chevronLeft')}Hồ sơ KH &amp; NCC</button></nav>
  <h1>${esc(title)}</h1><p>${esc(PERSON.name)} · Cá nhân • ${esc(PERSON.roles)}</p></header>`;

function stepOne(d, e, showBanner) {
  const f = (label, ctrl, { req = false, err = null } = {}) => field({ label, required: req, error: err, control: ctrl });
  const grid = `<div class="wfm-grid">
    ${f('Loại tổ chức', select({ value: d.type, hint: 'Chọn loại tổ chức' }).replace('class="t3-select', `class="t3-select${e.type ? ' is-invalid' : ''}`), { req: true, err: e.type })}
    ${f('Tên tổ chức', input({ value: d.name, hint: 'Nhập tên tổ chức', invalid: !!e.name }), { req: true, err: e.name })}
    ${f('Tên viết tắt', input({ value: d.shortName, hint: 'Nhập tên viết tắt' }))}
    ${f('Tên quốc tế', input({ value: d.intlName, hint: 'Nhập tên quốc tế' }))}
    ${f('SĐT tổ chức', input({ value: d.phone, hint: 'Nhập số điện thoại', invalid: !!e.phone }), { req: true, err: e.phone })}
    ${f('Email tổ chức', input({ value: d.email, hint: 'Nhập email' }))}
    <div class="wfm-wide">${f('MST', input({ value: d.taxCode, hint: 'Nhập MST (10 số, 12 số hoặc 10-3 số)' }))}</div></div>`;
  const need = [['Loại tổ chức', !!d.type && !e.type], ['Tên tổ chức', !!d.name.trim() && !e.name], ['SĐT tổ chức', !!d.phone.trim() && !e.phone]];
  const warn = showBanner ? banner('warning', 'Không thể chuyển đổi khi thiếu thông tin bắt buộc hoặc dữ liệu bị trùng.') : '';
  return `<div class="wfm-cols"><div class="wfm-stack">${warn}<section class="wfm-card"><header class="wfm-card__head"><h2>Thông tin tổ chức (mới)</h2></header>${grid}</section></div>
    <aside class="wfm-side wtf-side">
      <section class="wfm-sum wtf-contact"><h3>Cá nhân hiện tại sẽ được lưu làm người liên hệ chính</h3><div>${av(PERSON.name)}<span><b>${esc(PERSON.name)}</b><small class="wcn-mono">${esc(PERSON.phone)}</small></span></div></section>
      <section class="wfm-sum"><h3>Cần có để tiếp tục</h3><ul class="wfm-check">${need.map(([l, ok]) => `<li class="${ok ? 'is-ok' : ''}"><i>${ok ? icon('check') : ''}</i>${esc(l)}</li>`).join('')}</ul>
        <div class="wfm-sum__acts">${button('Tiếp', { full: true, disabled: showBanner }).replace('</span></button>', `</span>${icon('arrowRight')}</button>`)}${button('Huỷ', { variant: 'tertiary', full: true })}</div></section>
    </aside></div>`;
}

/** Bước 2 — Trước → Sau nằm ngang + cột phải "Sẽ thay đổi" (chọn qua /impeccable live, 2026-11-27). */
function stepTwo(d, error) {
  const pc = (name, sub, phone, cls = '') => `<div class="w2-pc ${cls}">${av(name, 48)}<span><b>${esc(name)}</b><small>${esc(sub)}</small><small class="wcn-mono">${esc(phone)}</small></span></div>`;
  const changes = [['Loại hồ sơ', 'Cá nhân', 'Tổ chức'], ['Tên', PERSON.name, d.name], ['SĐT chính', PERSON.phone, d.phone], ['Người liên hệ chính', '', PERSON.name]];
  return `<div class="wfm-cols"><div class="wfm-stack">${error ? banner('warning', error) : ''}<section class="wfm-card">
      <div class="w2-row"><div><p class="wtf-cap">Trước khi chuyển</p>${pc(PERSON.name, `Cá nhân  •  ${PERSON.roles}`, PERSON.phone)}</div><span class="w2-arrow">${icon('arrowRight')}</span><div><p class="wtf-cap">Sau khi chuyển</p>${pc(d.name, `Tổ chức  •  ${PERSON.roles}`, d.phone, 'is-new')}</div></div>
      <p class="wtf-cap w2-mt">Người liên hệ chính (từ hồ sơ cá nhân)</p>${pc(PERSON.name, 'Người liên hệ chính', PERSON.phone)}</section>
      ${banner('info', 'Lịch sử giao dịch và dữ liệu liên quan sẽ được giữ nguyên.')}</div>
    <aside class="wfm-side"><section class="wfm-sum"><h3>Sẽ thay đổi</h3><ul class="w2-list">${changes.map(([k, a, b]) => `<li><span>${esc(k)}</span><b>${a ? `<s>${esc(a)}</s> → ` : ''}${esc(b)}</b></li>`).join('')}</ul>
      <div class="wfm-sum__acts">${button('Xác nhận', { full: true })}${button('Quay lại', { variant: 'tertiary', full: true })}</div></section></aside></div>`;
}

export function transformPageWeb(state) {
  const EMPTY = { type: '', name: '', shortName: '', intlName: '', phone: '', email: '', taxCode: '' };
  if (state === 'blocked-permission' || state === 'blocked-stale') {
    return `<div class="t3-page wcn">${head('Chuyển thành tổ chức')}<div class="t3-form">${blockedState(state === 'blocked-permission' ? 'no-permission' : 'stale')}</div></div>`;
  }
  let step = 1; let body;
  if (state === 'step1') body = stepOne(EMPTY, {}, false);
  else if (state === 'step1-errors') { const d = { ...EMPTY, phone: '0912 34' }; body = stepOne(d, stepOneErrors(d), true); }
  else if (state === 'step1-duplicate') body = stepOne(ORG_DRAFT, { phone: 'Số điện thoại đã tồn tại trên hồ sơ khác.' }, false);
  else if (state === 'step1-filled') body = stepOne(ORG_DRAFT, {}, false);
  else { step = 2; body = stepTwo(ORG_DRAFT, state === 'step2-error' ? 'Không thể chuyển đổi hồ sơ. Vui lòng thử lại.' : null); }
  const submit = state === 'submitting' ? `<div class="t3-tsubmit">${centerLoading({ material: true })}</div>` : '';
  return `<div class="t3-page wcn wtf">${head(transformTitle({ blocked: null, step }))}${steps(step)}<div class="t3-body wfm t3-rel"><div class="wfm-scroll">${body}</div>${submit}</div></div>`;
}
```

`styles/form-web.css:113-157`

```css
/* PT-09 công tắc "Người liên hệ chính" (contactFormPageWeb) */
.wcf-prim { display: flex; align-items: center; justify-content: space-between; gap: 16px; padding: 12px 16px; border: 1px solid #E5E8EB /*border-default*/; border-radius: 8px /*radius-button*/; cursor: pointer; }
.wcf-prim > span:first-child { display: flex; flex-direction: column; }
.wcf-prim b { font-weight: 600; }
.wcf-prim small { font-size: 13px; line-height: 20px; color: #4A535E /*text-secondary*/; }

/* ---------- PT-11 Chuyển thành tổ chức (app/transform-web.js) */
.wtf-head { flex: 0 0 auto; padding: 12px 32px 12px; background: #FFFFFF /*surface-default*/; }
.wtf-head h1 { margin: 0; font-size: 22px; line-height: 32px; font-weight: 700; letter-spacing: -0.3px; }
.wtf-head p { margin: 0; font-size: 13px; color: #4A535E /*text-secondary*/; }
.wtf-stepbar { flex: 0 0 auto; padding: 4px 32px 14px; background: #FFFFFF /*surface-default*/; border-bottom: 1px solid #E5E8EB /*border-default*/; }
.wtf-steps { display: flex; align-items: center; gap: 10px; max-width: 640px; margin: 0; padding: 0; list-style: none; }
.wtf-steps li { display: flex; align-items: center; gap: 8px; color: #4A535E /*text-secondary*/; font-size: 13px; font-weight: 600; white-space: nowrap; }
.wtf-steps li > span { display: grid; place-items: center; width: 24px; height: 24px; border: 1px solid #D0D5DA /*border-strong*/; border-radius: 50%; font-size: 12px; }
.wtf-steps li > span .icon { width: 12px; height: 12px; }
.wtf-steps li.is-on { color: #26612F /*text-brand*/; }
.wtf-steps li.is-on > span, .wtf-steps li.is-done > span { border-color: #2F7A3A /*action-primary-default*/; background: #2F7A3A /*action-primary-default*/; color: #FFFFFF /*text-inverse*/; }
.wtf-steps__line { flex: 1 1 32px; height: 1px; background: #D0D5DA /*border-strong*/; }
.wtf-side { display: flex; flex-direction: column; gap: 16px; }
.wtf-av { display: grid; place-items: center; flex: 0 0 auto; border-radius: 50%; background: #EBF4EE /*surface-success*/; color: #26612F /*text-brand*/; font-size: 14px; font-weight: 700; }
.wtf-contact > div { display: flex; align-items: center; gap: 12px; }
.wtf-contact span { display: flex; flex-direction: column; } .wtf-contact b { font-weight: 700; } .wtf-contact small { color: #4A535E /*text-secondary*/; }
.wtf-prev { display: flex; flex-direction: column; }
.wtf-cap { margin: 0 0 6px; font-size: 12px; line-height: 18px; font-weight: 600; color: #4A535E /*text-secondary*/; }
.wtf-pc { display: flex; align-items: center; gap: 12px; margin-bottom: 14px; padding: 12px; border: 1px solid #D0D5DA /*border-strong*/; border-radius: 10px; background: #FFFFFF /*surface-default*/; }
.wtf-pc span:last-child { display: flex; flex-direction: column; } .wtf-pc b { font-weight: 700; } .wtf-pc small { font-size: 12px; color: #4A535E /*text-secondary*/; }
.wtf-arrow { display: block; margin: -6px 0 6px 24px; color: #2F7A3A /*action-primary-default*/; font-size: 18px; }
.wtf .wfm-sum__acts .t3-btn .icon { width: 16px; height: 16px; }
.wtf .t3-tsubmit { background: rgb(255 255 255 / .72); } /* web: lớp phủ đang chuyển trong suốt (bản cũ đặc gần đen) */

/* PT-11 bước 2 — Trước → Sau nằm ngang + "Sẽ thay đổi" */
.w2-row { display: grid; grid-template-columns: 1fr auto 1fr; align-items: end; gap: 12px; }
.w2-arrow { display: grid; place-items: center; width: 32px; height: 32px; margin-bottom: 30px; border-radius: 50%; background: #EBF4EE /*surface-brand*/; color: #2F7A3A /*action-primary-default*/; font-size: 16px; }
.w2-arrow .icon { width: 1em; height: 1em; }
.w2-pc { display: flex; align-items: center; gap: 12px; padding: 14px; border: 1px solid #D0D5DA /*border-strong*/; border-radius: 12px /*radius-card*/; background: #FFFFFF /*surface-default*/; }
.w2-pc span:last-child { display: flex; flex-direction: column; min-width: 0; }
.w2-pc b { font-weight: 700; }
.w2-pc small { font-size: 12px; line-height: 18px; color: #4A535E /*text-secondary*/; }
.w2-pc.is-new { border-color: #BDD9C2 /*border-brand*/; background: #EBF4EE /*surface-brand*/; }
.w2-mt { margin-top: 20px !important; }
.w2-list { list-style: none; margin: 0 0 16px; padding: 0; display: flex; flex-direction: column; gap: 10px; font-size: 13px; }
.w2-list li { display: flex; flex-direction: column; }
.w2-list span { font-size: 12px; line-height: 18px; color: #4A535E /*text-secondary*/; }
.w2-list b { font-weight: 600; }
.w2-list s { color: #4A535E /*text-secondary*/; font-weight: 500; text-decoration-color: #868E98 /*border-input*/; }
```


### Ánh xạ phần tử → Flutter

| Prototype | Flutter |
|---|---|
| `.mct-bar`, `.mfm-bar` | `PartnerNarrowBar` (10-8m) |
| `.mct-search`, `.wcn-search` | `PartnerSearchField` (10-8l) cao 40 |
| `.mct-group` / `.mct-row` | `PartnerListGroup` + `PartnerListRow` (10-8l) với `trailing: chevronRight` |
| `.mct-tag--ok` / `--warn`, `.wcn-tag` | `PartnerStatusPill('Chính', success)` / `('Ngừng hoạt động', warning)` |
| `.mct-fab` | `VFloatingActionButton` (giữ `Key('btn_add_contact_fab')`) |
| `.wcn-table`, `.wcn-ib` | `PartnerTable` + `PartnerRowIconButton(icon, tooltip, danger)` 32 bo `button`, hover `VColors.neutral50` |
| `.wcn-swap` | `Row` avatar 28 + tên → `arrowRight` `primary` → avatar + tên đậm, nền `background` bo 8 đệm 10 / 12 |
| `.wcf-prim`, `.mcf-sw` | `PartnerPrimarySwitchTile` (`VSwitch`) khung viền `borderDefault` bo 8 đệm 12 / 14 (web) / không khung trong nhóm (iPhone) |
| `.wsl-*` | `PartnerContactSelectDialog`: đầu 20 / 24, danh sách cuộn cao tối đa 420, dòng 56 ô tick 20 vuông bo 4 (`primary` khi chọn), chân gạch trên |
| `.mcs-*` | `PartnerContactSelectNarrow` |
| `.mtf-prog` | `PartnerStepBars(step, label)`: 3 đoạn cao 4 bo pill khe 6, `primary` / `borderStrong`; chữ `bodySmall` "**Bước n/3** · …" |
| `.wtf-steps` | `PartnerStepper(step)`: số tròn 24 (`primary` khi đang / ✓ khi xong / viền khi chưa) + nhãn, đoạn nối 1 × 40 |
| `.mtf-pcard`, `.w2-pc` | `PartnerTransformPersonCard(name, sub, phone, after)` |
| `.w2-list` | `PartnerChangeList(items)`: nhãn `bodySmall` `textSecondary` \| giá trị w600, cũ gạch |

## Bảng "Đang làm gì"

| Thứ bị thay | Đang làm gì | Sau khi sửa | Test giữ hành vi |
|---|---|---|---|
| PT-08 | Tìm, "⋯" không làm gì, FAB → sheet 2 lựa chọn, dòng → sheet thao tác, đổi chính / gỡ → toast, tải lại; về hồ sơ báo `onMutated` | Nguyên; bỏ "⋯"; web nút trên dòng + menu | có sẵn `partner_contacts_page_e2e_test`, `partner_contacts_page_action_error_test`, `partner_contact_action_sheet_test` |
| PT-09 | Lưu chữ trên app bar; trùng → sheet trùng; sửa nạp chi tiết; trạng thái ô nằm trong `PartnerContactForm`, hàm lưu đưa ra qua `onFormCreated` | Nút đáy / cột phải; đang lưu quay vòng; trạng thái ô ở trang (Q17) | có sẵn `partner_flows_error_test` ca form liên hệ |
| PT-10 | Trang chọn nhiều, widget tự gọi `repository.search`, bỏ người đã liên kết (`extra: List<String>`) → `pop` `List<Map>{'personPartnerId'}` | iPhone trang; web hộp thoại (**đổi có chủ đích**); tải / chọn qua `PartnerContactSelectCubit` (Q16); `extra` → `PartnerContactSelectArgs`; route vẫn trả `List<Map>` | có sẵn `R1-2: thêm người có sẵn…` (**sửa ca 1280**: kiểm hộp thay vì `PartnerContactSelectPage`), `partner_4w_behavior_preservation_test` `/partner/:id/contacts/select` |
| PT-11 | 2 bước + hộp xác nhận; trùng SĐT về bước 1; bị chặn quyền / dữ liệu cũ; thiếu `extra` về hồ sơ | Nguyên; không phủ đen | có sẵn `partner_transform_cubit_test`, `partner_transform_step_one_view_test`, `partner_transform_preview_view_test`, `R1-1` |

## Review Focus

1. **Web: mở "Chọn từ cá nhân", chọn 2 người, "Chọn (2)":** cả hai được thêm, bảng tải lại một lần, hộp đóng; Esc khi đang chọn không thêm ai. Test ở Task 3.
2. **Web: gõ thẳng URL `/partner/:id/contacts/select` ở 1280:** vẫn mở trang chọn (route giữ), `extra` null → không dòng phụ, loại trừ rỗng, không lỗi. Test ở Task 3.
6. **Chọn từ cá nhân không hiện người đã liên kết** ở cả hộp (web) lẫn trang (iPhone); `showPartnerContactSelect` trả `List<String>` id ở cả hai nhánh. Test ở Task 3.
7. **Form người liên hệ web: tick ✓ cột phải đổi khi gõ** (controller ở trang, Q17); "Lưu" ở chân / cột phải gọi cùng `_submit`. Test ở Task 2.
3. **PT-09 iPhone bấm "Lưu" khi thiếu họ tên:** lỗi dưới ô, không gọi RPC, cuộn tới ô. Test ở Task 2.
4. **PT-11 trùng SĐT từ máy chủ:** về bước 1, lỗi dưới ô SĐT, "Tiếp" vẫn bật, banner không hiện (giữ README 75). Test ở Task 4.
5. **Bàn phím:** web hàng nút trên dòng người liên hệ có tooltip + nhãn đọc màn hình, Tab tới được; iPhone chữ to 2.0 ở 320 không tràn. Test ở Task 2, 3.

---

### Task 0: Test giữ hành vi trên code cũ

**Files:**
- Modify: `apps/erp/test/features/partner/presentation/pages/partner_contacts_page_e2e_test.dart`

- [ ] **Step 1: Viết ca** (theo chữ / `Key`, 390 × 844):

```dart
testWidgets('T0: set primary asks, confirms, refreshes and toasts', …)
testWidgets('T0: remove contact asks and refreshes', …)
testWidgets('T0: add from existing people returns ids and refreshes once', …)
testWidgets('T0: contact form duplicate phone opens the duplicate sheet', …)
```

- [ ] **Step 2: Chạy, phải xanh trên code cũ** — `cd apps/erp && flutter test test/features/partner/presentation/pages/partner_contacts_page_e2e_test.dart`

### Task 1: Prototype (Q13) + ảnh

**Files:**
- Modify: `specs/themes/theme-03/03.design/prototype/html/app/{transform-web.js,cases.js}`, `styles/form-web.css`, `README.md`

- [ ] **Step 1:** `transformPageWeb('submitting')`: bỏ `t3-tsubmit` (và rule `.wtf .t3-tsubmit` ở `form-web.css:141`); thân `wfm-scroll` mờ 0.4 + `aria-busy`; cột phải "Quay lại" tắt, "Xác nhận" → "Đang chuyển…" có vòng. Sửa mô tả ca `transform__submitting`; README điểm 56, 61, 65, 66, 69, 71, 72 (nhãn), 74: "sửa ở 10-8o".
- [ ] **Step 2:** `node --test` PASS; `DEVICE=web node tools/capture.mjs transform__submitting`; chép lại `proto-transform__submitting-1280.png`.

### Task 2: Người liên hệ (PT-08) + form (PT-09) + sheet / hộp

**Files:**
- Create: `presentation/widgets/contacts/{partner_contacts_narrow,partner_contacts_wide,partner_contact_form_narrow,partner_contact_form_wide,partner_primary_switch_tile,partner_row_icon_button}.dart`
- Create: `presentation/widgets/contacts/partner_contact_form_fields.dart` (Q17)
- Modify: `pages/partner_contacts_page.dart`, `pages/partner_contact_form_page.dart` (Q17: giữ controller + `_submit`), `widgets/{partner_contact_action_sheet,partner_contact_change_primary_dialog,partner_contact_remove_dialog,partner_contact_add_method_sheet,partner_contact_form,partner_contacts_error_body,partner_contact_empty_illustration}.dart`, `logic/partner_rules.dart` (Q18)
- Delete (Q15): `widgets/{partner_contacts_loaded_body,partner_contact_tile}.dart` — `Key` theo Q20
- Test: `presentation/pages/partner_contacts_page_e2e_test.dart`, `partner_contacts_page_action_error_test.dart`, `presentation_module/widgets/partner_contact_action_sheet_test.dart`, `partner_flows_error_test.dart`, `logic/partner_rules_test.dart` (Q18), `presentation/partner_4w_wide_layout_test.dart` (ca `R1-2: vào "Người liên hệ" rồi quay lại`: 1280 về bằng crumb "‹ Hồ sơ KH & NCC" thay tooltip "Quay lại" — **sửa ca**, giữ kỳ vọng search +1)

**Interfaces:**
- Produces:

```dart
Future<bool?> showPartnerChangePrimary(BuildContext context, {required String from, required String to}); // isWideLayout: hộp cảnh báo; hẹp: sheet (không tự bọc VBottomSheet)
Future<bool?> showPartnerRemoveContact(BuildContext context);                                         // isWideLayout: hộp hệ quả (đổi PartnerConsequenceResult → bool); hẹp: sheet cũ
abstract final class PartnerRules { static bool canSetPrimary(PartnerContactDto c); }                  // Q18
class PartnerContactFormFields { /* controller họ tên, SĐT, email, ghi chú; role; isPrimary; lỗi từng ô; FocusNode + GlobalKey từng ô để cuộn tới */ }
class PartnerContactFormNarrow extends StatelessWidget { /* fields, isSubmitting, errorMessage, onSave, onCancel; onSave luôn bật trừ khi submitting */ }
class PartnerContactFormWide extends StatelessWidget { /* như trên + PartnerSaveSummary nghe Listenable.merge(controllers) */ }
```

- [ ] **Step 1: Viết test**

```dart
testWidgets('390: compact list rows with tags and chevron; no ⋯ button', …)
testWidgets('390: tapping a row opens the actions sheet', …)
testWidgets('1280: table with row buttons; star only when allowed', …)
testWidgets('1280: row tap opens the row menu; Esc closes', …)
testWidgets('1280: header add button opens a two-item menu', …)
testWidgets('1280: change primary alert shows from → to and confirms', …)
testWidgets('1280: remove dialog lists consequences and confirms', …)
testWidgets('390: change primary sheet has one drag handle', …)      // đếm hộp 40 × 4 == 1
testWidgets('390: contact form footer Hủy | Lưu, Lưu enabled while missing, errors under fields', …)
testWidgets('save with errors scrolls to the first error field and focuses it; no RPC', …) // Review Focus 3; cuộn đáy, thiếu họ tên → ô họ tên trong khung nhìn + có focus, repo không có createContact
testWidgets('900: change primary / remove open as dialogs, not sheets', …)                 // ngưỡng isWideLayout, không theo showVAdaptiveSheet
test('canSetPrimary: false when primary or inactive', …)                                    // partner_rules_test
testWidgets('saving shows a spinner and disables fields and buttons (both layouts)', …) // Q7
testWidgets('1280: contact form summary checks and crumb back', …)
testWidgets('320 at text scale 2.0 does not overflow', …)
```

- [ ] **Step 2: Chạy → FAIL** — `flutter test test/features/partner/presentation/pages/partner_contacts_page_e2e_test.dart test/features/partner/presentation/pages/partner_contacts_page_action_error_test.dart test/features/partner/presentation_module/widgets/partner_contact_action_sheet_test.dart test/features/partner/presentation_module/widgets/partner_flows_error_test.dart test/features/partner/logic/partner_rules_test.dart test/features/partner/presentation/partner_4w_wide_layout_test.dart`
- [ ] **Step 3: Cài đặt** Q1–Q8, Q17, Q18, Q20 (phần người liên hệ).
- [ ] **Step 4: Chạy → PASS** (lệnh Step 2)

### Task 3: Chọn từ cá nhân (PT-10)

**Files:**
- Create: `logic/{partner_contact_select_cubit,partner_contact_select_state}.dart` (Q16), `widgets/contacts/{partner_contact_select_narrow,partner_contact_select_dialog,partner_select_row,partner_contact_select_args}.dart`
- Modify: `pages/partner_contact_select_page.dart` (nhận `PartnerContactSelectArgs`, tạo cubit), `pages/partner_contacts_page.dart` (`_showAddMethodSheet` / menu gọi `showPartnerContactSelect`), `widgets/partner_detail_add_contact_flow.dart` (Q19), `apps/erp/lib/core/router/app_router.dart` (route `partner.contacts.select`: đọc `extra` là `PartnerContactSelectArgs` / `List<String>` / `null`), `presentation.dart` (export nếu cần)
- Delete (Q15): `widgets/partner_contact_select_list.dart` — `Key` theo Q20
- Test: Create `logic/partner_contact_select_cubit_test.dart`, `presentation/pages/partner_contact_select_test.dart`; Modify `presentation/partner_4w_wide_layout_test.dart` (ca `R1-2: thêm người có sẵn từ hồ sơ` ở 1280: kiểm `PartnerContactSelectDialog` thay `PartnerContactSelectPage` — **đổi có chủ đích**, giữ kỳ vọng `addContact` + search +1); chạy lại `presentation/partner_4w_behavior_preservation_test.dart`, `presentation_module/widgets/partner_flows_error_test.dart` (giả lập route vẫn `pop` `List<Map>`)

**Interfaces:**
- Produces:

```dart
class PartnerContactSelectArgs { const PartnerContactSelectArgs({this.excludePersonPartnerIds = const [], this.organizationName}); }
class PartnerContactSelectCubit extends Cubit<PartnerContactSelectState> {
  PartnerContactSelectCubit({required PartnerRepository repository, List<String> excludePersonPartnerIds = const []});
  Future<void> load([String? query]); Future<void> retry(); void toggle(String partnerId);
}
// state: items, selectedIds, isLoading, errorMessage, query
Future<List<String>?> showPartnerContactSelect(BuildContext context, {required String organizationId, String? organizationName, List<String> excludePersonPartnerIds = const []});
// isWideLayout: showPartnerDialog(maxWidth: 560) → id; hẹp: context.push('/partner/$id/contacts/select', extra: PartnerContactSelectArgs(...)) rồi đọc List<Map>['personPartnerId'] → id; huỷ / Esc → null
```

- [ ] **Step 1: Viết test**

```dart
testWidgets('390: square checkboxes on the right, count line, Chọn (n) disabled at 0', …)
testWidgets('390: load error dims search, shows Thử lại and retries; footer only Hủy', …)
testWidgets('1280: select opens as a dialog over the contacts table', …)
testWidgets('1280: Chọn (2) returns two ids; Esc returns null', …)
testWidgets('1280: deep link to /contacts/select still renders the page', …)   // extra null: không dòng phụ, không lỗi
testWidgets('dialog and page hide already linked people', …)                     // excludePersonPartnerIds
testWidgets('390: subtitle Thêm vào <tổ chức> from args', …)
// partner_contact_select_cubit_test
test('load filters excluded ids and keeps only active persons query', …)
test('new search keeps selections still in results', …)
test('error sets message; retry reloads', …)
```

- [ ] **Step 2: Chạy → FAIL** — `flutter test test/features/partner/logic/partner_contact_select_cubit_test.dart test/features/partner/presentation/pages/partner_contact_select_test.dart test/features/partner/presentation/partner_4w_wide_layout_test.dart`
- [ ] **Step 3: Cài đặt** Q9, Q10, Q16, Q19, Q20 (phần chọn).
- [ ] **Step 4: Chạy → PASS** (lệnh Step 2) và `flutter test test/features/partner/presentation/partner_4w_behavior_preservation_test.dart test/features/partner/presentation_module/widgets/partner_flows_error_test.dart test/features/partner/presentation/pages/partner_contacts_page_e2e_test.dart`

### Task 4: Chuyển thành tổ chức (PT-11)

**Files:**
- Create: `widgets/transform/{partner_transform_narrow,partner_transform_wide,partner_step_bars,partner_stepper,partner_transform_person_card,partner_change_list}.dart`
- Modify: `pages/partner_transform_page.dart`, `widgets/{partner_transform_step_one_view,partner_transform_organization_form,partner_transform_preview_view,partner_transform_primary_contact_card,partner_transform_blocking_banner}.dart`
- Delete (Q15): `widgets/{partner_transform_stepper,partner_transform_field,partner_transform_preview_card}.dart` — `Key('transform_step_connector_1/2')` sang `PartnerStepper` (Q20)
- Test: `presentation_module/widgets/{partner_transform_step_one_view_test,partner_transform_preview_view_test}.dart` (ca kiểm `transform_step_connector_*` chuyển sang 1280; ca 390 kiểm `transform_step_bar_1..3`), `logic/partner_transform_cubit_test.dart` (không đổi), `presentation/pages/partner_detail_e2e_test.dart` (dùng `transform_continue`, `transform_preview_continue`, `wgt_e01_u06_fr01_01` — chạy lại)

- [ ] **Step 1: Viết test**

```dart
testWidgets('390: three progress bars and Bước 1/3 label, no handle-like bar', …) // Key('transform_step_bar_1..3')
testWidgets('1280: stepper keeps transform_step_connector_1/2', …)
testWidgets('390: fields use standard labels; footer lists missing items', …)   // 'Cần có để tiếp tục: loại tổ chức, tên tổ chức, SĐT tổ chức'
testWidgets('1280: horizontal stepper, two-column grid, side summary with Tiếp', …)
testWidgets('1280: step 2 before → after and change list', …)                     // 'Cá nhân' gạch → 'Tổ chức'
testWidgets('submitting dims the body without a dark overlay; Quay lại disabled; Đang chuyển… spins', …) // Q13 cả hai khung
testWidgets('server duplicate phone returns to step 1 with the field error', …)
testWidgets('320 at text scale 2.0 does not overflow', …)
```

- [ ] **Step 2: Chạy → FAIL** — `flutter test test/features/partner/presentation_module/widgets/partner_transform_step_one_view_test.dart test/features/partner/presentation_module/widgets/partner_transform_preview_view_test.dart`
- [ ] **Step 3: Cài đặt** Q11–Q14.
- [ ] **Step 4: Chạy → PASS** (lệnh Step 2) và `flutter test test/features/partner/logic/partner_transform_cubit_test.dart test/features/partner/presentation/pages/partner_detail_e2e_test.dart`

### Task 5: Golden + đối chiếu ảnh + đóng Theme 3

**Files:**
- Create: `apps/erp/test/features/partner/presentation/partner_contacts_golden_test.dart`
- Modify: `docs/refactor/PLAN.md` (dòng Theme 3 bảng 10-8), `docs/refactor/CHECKLIST.md`

- [ ] **Step 1: Golden** theo khuôn 10-8l Task 5; dữ liệu `contacts.js` (`CONTACTS`, `ORG`, `PEOPLE`), `transform.js` (`PERSON`, `ORG_DRAFT`). Mọi ca ở mục Ảnh × 390 / 1280 → `img/10-8o/flutter-<ca>-<rộng>.png`.
- [ ] **Step 2: Chạy** — `flutter test test/features/partner/presentation/partner_contacts_golden_test.dart --update-goldens`
- [ ] **Step 3: So từng cặp**, sửa lệch > 2 px; ghi lệch chấp nhận ở mục Kết quả.
- [ ] **Step 4: Kiểm toàn phạm vi**

Run: `cd apps/erp && flutter test test/features/partner && dart analyze lib test && dart run tool/check_feature_imports.dart`
Expected: PASS; không info / warning mới ở `features/partner`; không vi phạm import mới.

- [ ] **Step 5: PLAN.md** — dòng Theme 3 bảng 10-8: cột "Plan chuyển Flutter" 10-8l…o ✅, cột "Xong" ghi ngày + "còn kiểm tay".

## Kiểm tay (người dùng)

- [ ] iPhone: tìm người liên hệ, thêm mới (thiếu, trùng, đủ), sửa, đặt chính, gỡ, chọn từ cá nhân (lỗi → Thử lại); chuyển thành tổ chức (thiếu, trùng SĐT, đủ → xác nhận → toast).
- [ ] Web 1280 và 900: nút trên dòng + menu dòng (Esc), hộp đổi chính / gỡ, hộp chọn nhiều, form liên hệ cột phải, chuyển đổi 3 bước, đang chuyển không phủ đen.
- [ ] CHECKLIST PT-08…PT-11 cột "Mới".

## Kết quả

<!-- người làm ghi -->

- Task 0–5 làm xong; `PartnerContactForm` (widget cũ, cơ chế `onFormCreated`) **xoá** — `PartnerContactFormNarrow` / `Wide` tự dựng ô (Q17).
- Q19: vòng `repository.addContact` trong `partner_detail_add_contact_flow.dart` vẫn gọi repository từ presentation — dọn ở việc sau.
- Golden: 32 / 33 ca × 390 / 1280 (thiếu `contacts__toast-added`: toast hiện sau luồng thêm, chụp tay khi kiểm tay).
- Lệch chấp nhận: thanh bước web nằm dưới đường kẻ của crumb header (prototype chung một khối đầu trang); iPhone không có thanh trạng thái giả `09:41`.
- Kiểm: `flutter test test/features/partner` 691 xanh; `dart analyze` không có info / warning ở `features/partner`; `check_feature_imports` còn 1 vi phạm partner có sẵn (`data/partner_repository.dart` → `logic/partner_rules.dart`, từ trước plan).

## Review

<!-- Claude ghi -->

**2026-11-28 — review plan trước duyệt (đã sửa vào plan):**

- Q10: route cũ trả `List<Map>{'personPartnerId'}` chứ không phải `List<String>`; chữ ký thiếu `excludePersonPartnerIds` (TH-03 FR-01 PT-10) → sửa Q10, chữ ký Task 3.
- Q9: route không có tên tổ chức → thêm `PartnerContactSelectArgs` (Q16), gõ URL thì bỏ dòng phụ.
- Test vỡ chưa liệt kê: `partner_4w_wide_layout_test` (2 ca R1-2 ở 1280), `partner_4w_behavior_preservation_test`, `partner_detail_e2e_test`; tên file sai `partner_wide_layout_test` → sửa Task 2, 3, 4.
- `Key` trong file bị xoá đang được test dùng → Q20.
- `PartnerContactSelectList` gọi repository từ widget → `PartnerContactSelectCubit` (Q16).
- Form liên hệ: trạng thái ô kẹt trong `PartnerContactForm` + `onFormCreated` → đưa lên trang (Q17); thêm test cuộn tới ô lỗi.
- `canSetPrimary` chưa có → `PartnerRules.canSetPrimary` (Q18). Luồng thêm từ hồ sơ ở `partner_detail_add_contact_flow.dart` (Q19).
- Nhỏ: Q7 ghi đúng hiện trạng; Q13 web là lớp phủ trắng 72%, iPhone đã sửa; Q14 ghi rõ giữ "không điền sẵn"; ràng buộc rẽ nhánh theo `isWideLayout` (840–1023).

**2026-11-29 — review code (đã sửa thẳng vào code):**

- R1 🔴 Số điện thoại trên bảng người liên hệ và thẻ người chuyển đổi (web) dùng `fontFamily: 'JetBrains Mono'` — font gói phải là `VTypography.monoFontFamily` (`packages/c45_design_system/JetBrains Mono`), nên app rơi về font thường. Sửa `partner_contacts_wide.dart`, `partner_transform_wide.dart`.
- R2 🔴 Form người liên hệ không bao giờ nhận tên tổ chức (route `contacts/new` / `edit` không truyền) → mất dòng phụ iPhone (Q5) và tên tổ chức ở cột tóm tắt / crumb web (Q6). Thêm `PartnerContactFormArgs` (route vẫn nhận `PartnerContactDto` cũ), trang người liên hệ và luồng thêm từ hồ sơ truyền tên.
- R3 🟠 "Chọn từ cá nhân" mở từ hồ sơ không truyền `organizationName` → iPhone mất "Thêm vào <tổ chức>", hộp web mất dòng tên (Q9, Q10). Sửa `partner_detail_page.dart` + `partner_detail_add_contact_flow.dart`.
- R4 🟠 Bảng người liên hệ web kéo trắng hết chiều cao màn (prototype cao vừa số dòng) và có tiêu đề cột "Thao tác" (prototype không có). Thêm `PartnerTable.shrinkWrap`, bỏ tiêu đề cột nút.
- R5 🟠 Thanh 3 bước web trải hết bề ngang: `ConstrainedBox(maxWidth: 640)` nằm dưới ràng buộc chặt nên vô hiệu → bọc `Align` (form-web.css:125).
- R6 🟡 Đang chuyển (iPhone) mờ 0.6, Q13 ghi `VOpacity.disabled` (0.4) như web → sửa.
- R7 🟡 `PartnerContactSelectCubit.load` không chặn kết quả tìm cũ về muộn (gõ nhanh → danh sách của từ khoá trước đè lên) → thêm số thứ tự yêu cầu, bỏ kết quả cũ / khi cubit đã đóng.
- R8 🟡 `PartnerContactForm` cũ còn nằm trong `presentation.dart` dù không ai dùng → xoá (Q17).
- R9 🟡 Golden: harness thiếu `VTheme.lightTheme` (chữ avatar thành ô đen, font số sai) và còn băng DEBUG; chỉ có 11 / 33 ca → thêm `debugShowCheckedModeBanner: false`, theme, 21 ca còn thiếu; chụp lại toàn bộ.
- R10 (có sẵn, sửa kèm) `logic/partner_transform_cubit.dart`, `partner_transform_submit_state.dart` import `presentation/widgets/partner_transform_blocked_state.dart` (vi phạm R2) → chuyển `PartnerTransformBlockedKind` sang `logic/partner_transform_blocked_kind.dart`, widget `export` lại.
- Còn mở (ngoài phạm vi, không sửa): đổi người liên hệ chính khi tổ chức **chưa có** người chính → hộp ghi "<X> hiện đang là người liên hệ chính… <X> sẽ trở thành…" (`orElse: () => contact`, có từ trước); `data/partner_repository.dart` → `logic/partner_rules.dart` (R1 import, từ 10-8m); thân ô form liên hệ lặp giữa `_narrow` / `_wide`.

