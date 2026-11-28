# 10-8m Tạo / sửa hồ sơ KH & NCC — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** PT-05 Tạo / sửa hồ sơ, PT-04 Trùng hồ sơ, PT-06 Chọn khu vực hành chính và hộp "Rời khỏi màn hình?" có bố cục iPhone và web đúng prototype Theme 3; form thành một trang (bỏ đóng / mở mục và "Bỏ qua | Tiếp"); có sẵn đầu trang có đường dẫn, khung "form + cột tóm tắt" và hộp cảnh báo canh trái cho 10-8n, 10-8o.

**Architecture:** `PartnerCreateCubit` bỏ phần chuyển mục (`activeSection`, `completedSections`, skip / continue). `PartnerCreatePage` giữ cubit, `PopScope`, sheet trùng, cuộn tới lỗi; bên trong `PartnerFormNarrow` (← `form-mobile.js`) / `PartnerFormWide` (← `form-web.js`). Ô nhập là widget dùng chung giữa hai khung (cùng `TextEditingController` do trang giữ), chỉ cách xếp khác (một cột / lưới 2 cột).

**Tech Stack:** Flutter 3.44.8, flutter_bloc, go_router 17.5.0, `c45_design_system` 1.10.0.

**Spec:** bản thiết kế "10-8: Theme 3 về Flutter" duyệt trong chat 2026-11-27, phần chung ở [10-8l](10-8l-nen-danh-sach-doi-tac-flutter.md#thiết-kế-đã-duyệt-phần-chung-cho-10-8lo) (kể cả bảng token / icon). Nguồn hình: `app/form-web.js`, `app/form-mobile.js`, `styles/form-web.css`, `styles/form-mobile.css`, phần thuần `app/form.js`. **Làm sau 10-8l** (`showPartnerDialog`, `PartnerDialogCloseButton`, `isWideLayout`).

## Global Constraints

- Chữ, nhãn, gợi ý, câu lỗi, RPC, route giữ nguyên, trừ Quyết định. Giữ `Key('wgt_e01_u02_fr02_01')` (tạo), `Key('wgt_e01_u03_fr01_01')` (sửa) và mọi `Key` ô nhập đang có trong `partner_*_section.dart` (grep `Key('` trước khi xoá file).
- Route `/partner/new`, `/partner/:id/edit` vẫn ngoài khung (web không thanh bên, như prototype).
- Màu / chữ / icon theo bảng token ở 10-8l. Không sửa `c45_design_system`.
- Chỉ chạy test liệt kê ở từng task; **không** chạy `flutter test` toàn app.

## Quyết định

| # | Quyết định | Lý do |
|---|---|---|
| Q1 | Bỏ đóng / mở từng mục và hàng "Bỏ qua \| Tiếp": cubit xoá `activeSection`, `completedSections`, `setActiveSection`, `skipActiveSection`, `continueActiveSection`, `_advance`; `PartnerCreateFormValidator.validateSection`, `firstErrorSection` thay bằng `firstErrorField(Map<String,String> errors) → String?` theo thứ tự ô trên form | Thiết kế đã duyệt |
| Q2 | Lưu lỗi kiểm ở app → trang `Scrollable.ensureVisible` tới ô lỗi đầu tiên (`GlobalKey` từng ô, `alignment: 0.1`) rồi `requestFocus` (lỗi `roles` → chỉ cuộn, không focus). Validator không sinh lỗi ở mục giao hàng / ghi chú nên mục thu gọn (Q3) không bao giờ chứa ô lỗi — **không** làm nhánh "mở mục thu gọn khi lỗi" | Thay "mở mục lỗi đầu tiên" (README điểm 19) |
| Q3 | iPhone: "Địa chỉ giao hàng", "Ghi chú" thu gọn thành dòng `mfm-more` khi trống và chưa mở; chạm → mở (trạng thái ở trang, `Set<PartnerCreateSection> _expanded`); có dữ liệu → luôn mở. Web: mọi mục mở | `form-mobile.js:66-75` |
| Q4 | Tiêu đề mục bỏ số ("Vai trò giao dịch", "Thông tin cá nhân"…). Nhãn: iPhone vai trò + thông tin chính "Bắt buộc"; người liên hệ, giao hàng, ghi chú "Tùy chọn"; hoá đơn "Tùy chọn" với cá nhân, không nhãn với tổ chức. Web: thẻ có số tròn (`wfm-n`) + "Bắt buộc" (vai trò, thông tin) / "Tùy chọn" (người liên hệ, giao hàng, ghi chú) / hoá đơn không nhãn; thẻ khoá "1 Loại hồ sơ 🔒 Cá nhân" đầu cột. **Màu nhãn khác nhau giữa hai khung:** iPhone "Bắt buộc" `surfaceBrand` / `textBrand` (`.mfm-tag.is-req`); web "Bắt buộc" `dangerBg` / `textDanger` (`.wfm-req`); "Tùy chọn" iPhone `VColors.neutral150` / `textSecondary`, web `surfaceSubtle` / `textSecondary` | Hai khung prototype (`form-mobile.css:16-17`, `form-web.css:16-18`) |
| Q5 | Chân: iPhone dính, `SafeArea(bottom)` (**sửa lỗi 18**), dòng ⓘ "Cần có để lưu: vai trò, họ và tên, SĐT chính" (chỉ phần thiếu) hoặc "Chưa có thay đổi để lưu." (sửa, chưa đổi); bị chặn quyền → không có dòng; "Hủy" \| "Lưu & Xem" / "Lưu thay đổi". Web: cột phải 300 dính (`wfm-side`): ô icon + tên (hoặc "Cá nhân mới" / "Tổ chức mới") + vai trò ("Chưa có vai trò"), "Cần có để lưu" 3 dòng ✓, câu "Chưa có thay đổi để lưu.", "Lưu…" + "Hủy" | `form-mobile.js:77-106`, `form-web.js:80-98` |
| Q6 | Nút lưu tắt theo `state.canSubmit` (không đổi). iPhone ← là chevron 44 (`mfm-back`), tiêu đề + "Loại hồ sơ: Cá nhân"; web đầu trang `PartnerWebCrumbHeader` "‹ KH & NCC" (tạo) / "‹ Hồ sơ KH & NCC" (sửa) + tiêu đề 22; ← / đường dẫn đều qua kiểm "Rời khỏi màn hình?" như nút Hủy | `form-mobile.js:91`, `form-web.js:103` |
| Q7 | **Sửa lỗi 27:** hồ sơ mở màn sửa kèm `extra: PartnerType` (`partner_detail_page.dart:89` `context.push<bool>('/partner/$partnerId/edit', extra: …partnerType)`); router đọc `state.extra is PartnerType ? state.extra as PartnerType : null` (không ép `as PartnerType?` — `extra` kiểu khác sẽ văng). `PartnerCreatePage.edit` nhận `PartnerType? partnerType`; **cubit không đổi**. Tiêu đề lúc tải: có `partnerType` → "Chỉnh sửa cá nhân / tổ chức"; `null` → "Chỉnh sửa KH & NCC"; tải xong → theo `state.partnerType`. Vòng tải: `VLoading` (thay `CircularProgressIndicator`). Sửa prototype ca `form__edit-loading` ("Chỉnh sửa tổ chức") | Tiêu đề "Chỉnh sửa cá nhân" khi sửa tổ chức |
| Q8 | Khe ô đều 16 (`.t3-form` / `wfm-grid` gap) — **sửa lỗi 21**; ô nhiều dòng đệm ngang 12 như ô một dòng (**lỗi 24**); nhãn ô tỉnh / xã cùng kiểu nhãn ô khác, viền `borderInput`, tắt mờ `VOpacity.disabled` (**lỗi 23**) | README 21, 23, 24 |
| Q9 | Banner thiếu hoá đơn (tổ chức) chỉ hiện khi đã nhập ít nhất một trong ba ô MST / tên HĐ / địa chỉ HĐ **hoặc** đã bấm lưu (**sửa lỗi 22** phần "hiện ngay khi vừa mở"). Không đổi việc chặn lưu (BR giữ như cũ). Prototype sửa theo ở Task 1 (hiện đang hiện banner ngay: `form-web.js:50`, `form-mobile.js:45`) | README 22; `invoiceWarning` vẫn là nguồn chữ |
| Q10 | Trùng hồ sơ: iPhone giữ sheet hiện có; web hộp 600 so sánh "Bạn đang nhập" \| "Hồ sơ đã có (n)", ô trùng nền `dangerBg` + "⚠ Trùng", nút canh phải. **Sửa lỗi 30 (phần "luôn mở hồ sơ đầu tiên")**: mỗi thẻ khớp (iPhone) / khối hồ sơ (web) bấm được, mở đúng hồ sơ đó, có `›` 20 `textMuted`; nút "Đi đến hồ sơ" / "Xem chi tiết" giữ mở hồ sơ đầu | `form-web.js:121-151` |
| Q11 | Khu vực: iPhone sheet cao 75% `PartnerUnitPickerSheet` hai tab gạch chân, dòng 52, "N xã/phường" phải, dòng chọn nền `surfaceBrand` + ✓; web hộp 640 × 600 lưới 2 cột, **một** nút Đóng (**sửa lỗi 32**). Sắp xếp theo `VTextNormalizer.normalizeForSearch`, bằng nhau so chuỗi gốc (**sửa lỗi 31**, như 10-8h Q12) | `form-mobile.js:109-130`, `form-web.js:153-175` |
| Q12 | Rời màn: iPhone giữ sheet hiện có (`showPartnerLeaveFormDialog`); web `PartnerAlertDialog` (⚠ vàng, "Ở lại chỉnh sửa" \| "Rời khỏi" đỏ) | `form-web.js:177-182` |
| Q13 | Lỗi chung / xung đột phiên bản: `VBanner(tone: danger)` đầu cột như cũ (giữ README 28 — không thêm nút tải lại) | Prototype giữ |
| Q14 | Xoá file hết người dùng **sau Task 3** (bước cuối Task 3): `partner_form_field_row.dart` (đã chết), `partner_ward_search_dropdown.dart` (chết nhưng **còn export ở `lib/features/partner/presentation.dart`** — xoá dòng export cùng lúc), `partner_compact_field.dart` (còn `partner_note_section.dart:6` dùng `PartnerCompactMultilineTextField` → xoá sau khi thay mục ghi chú), `partner_section_shell.dart`, `partner_form_section.dart` (còn `partner_create_form.dart` dùng → xoá sau khi thay form). Grep lại trước khi xoá | README 34 (chỉ `PartnerCompactTextField` / `Dropdown` là chết sẵn); phần còn lại hết người dùng sau khi thay form |
| Q15 | Web: `PartnerFieldGrid` về **một cột** khi bề ngang thẻ < 640 (prototype không có ngưỡng này — `.wfm-grid` luôn 2 cột). Chấp nhận ảnh 840 lệch prototype; ảnh 1280 vẫn 2 cột như prototype | Ở 840 × 900 thẻ chỉ còn ~450, lưới 2 cột quá chật |
| Q16 | Hỏi "Rời khỏi màn hình?" áp cho ← / "‹ KH & NCC" / Hủy / back hệ thống (Android, `Navigator.maybePop`). **Nút back trình duyệt (Flutter web) không chặn được** bằng `PopScope` (go_router đổi URL) — ghi giới hạn đã biết, kiểm tay, không viết widget test | Giới hạn Flutter web |

## Ảnh

Nguồn: `tools/proto-final/`, chép 2026-11-27. Chụp lại ở Task 1: `form__edit-loading` (Q7), `duplicate__*` (Q10), `picker__*` (Q11). Cột Flutter: golden `img/10-8m/flutter-<ca>-{390,1280}.png`.

| Ca | Proto 390 | Flutter 390 | Proto 1280 | Flutter 1280 |
|---|---|---|---|---|
| form__person-new | ![](img/10-8m/proto-form__person-new-390.png) | ![](img/10-8m/flutter-form__person-new-390.png) | ![](img/10-8m/proto-form__person-new-1280.png) | ![](img/10-8m/flutter-form__person-new-1280.png) |
| form__person-role-error | ![](img/10-8m/proto-form__person-role-error-390.png) | ![](img/10-8m/flutter-form__person-role-error-390.png) | ![](img/10-8m/proto-form__person-role-error-1280.png) | ![](img/10-8m/flutter-form__person-role-error-1280.png) |
| form__person-main-filled | ![](img/10-8m/proto-form__person-main-filled-390.png) | ![](img/10-8m/flutter-form__person-main-filled-390.png) | ![](img/10-8m/proto-form__person-main-filled-1280.png) | ![](img/10-8m/flutter-form__person-main-filled-1280.png) |
| form__person-main-errors | ![](img/10-8m/proto-form__person-main-errors-390.png) | ![](img/10-8m/flutter-form__person-main-errors-390.png) | ![](img/10-8m/proto-form__person-main-errors-1280.png) | ![](img/10-8m/flutter-form__person-main-errors-1280.png) |
| form__org-new | ![](img/10-8m/proto-form__org-new-390.png) | ![](img/10-8m/flutter-form__org-new-390.png) | ![](img/10-8m/proto-form__org-new-1280.png) | ![](img/10-8m/flutter-form__org-new-1280.png) |
| form__org-contact | ![](img/10-8m/proto-form__org-contact-390.png) | ![](img/10-8m/flutter-form__org-contact-390.png) | ![](img/10-8m/proto-form__org-contact-1280.png) | ![](img/10-8m/flutter-form__org-contact-1280.png) |
| form__org-invoice | ![](img/10-8m/proto-form__org-invoice-390.png) | ![](img/10-8m/flutter-form__org-invoice-390.png) | ![](img/10-8m/proto-form__org-invoice-1280.png) | ![](img/10-8m/flutter-form__org-invoice-1280.png) |
| form__org-invoice-partial | ![](img/10-8m/proto-form__org-invoice-partial-390.png) | ![](img/10-8m/flutter-form__org-invoice-partial-390.png) | ![](img/10-8m/proto-form__org-invoice-partial-1280.png) | ![](img/10-8m/flutter-form__org-invoice-partial-1280.png) |
| form__delivery-empty | ![](img/10-8m/proto-form__delivery-empty-390.png) | ![](img/10-8m/flutter-form__delivery-empty-390.png) | ![](img/10-8m/proto-form__delivery-empty-1280.png) | ![](img/10-8m/flutter-form__delivery-empty-1280.png) |
| form__delivery | ![](img/10-8m/proto-form__delivery-390.png) | ![](img/10-8m/flutter-form__delivery-390.png) | ![](img/10-8m/proto-form__delivery-1280.png) | ![](img/10-8m/flutter-form__delivery-1280.png) |
| form__note | ![](img/10-8m/proto-form__note-390.png) | ![](img/10-8m/flutter-form__note-390.png) | ![](img/10-8m/proto-form__note-1280.png) | ![](img/10-8m/flutter-form__note-1280.png) |
| form__submitting | ![](img/10-8m/proto-form__submitting-390.png) | ![](img/10-8m/flutter-form__submitting-390.png) | ![](img/10-8m/proto-form__submitting-1280.png) | ![](img/10-8m/flutter-form__submitting-1280.png) |
| form__general-error | ![](img/10-8m/proto-form__general-error-390.png) | ![](img/10-8m/flutter-form__general-error-390.png) | ![](img/10-8m/proto-form__general-error-1280.png) | ![](img/10-8m/flutter-form__general-error-1280.png) |
| form__blocked | ![](img/10-8m/proto-form__blocked-390.png) | ![](img/10-8m/flutter-form__blocked-390.png) | ![](img/10-8m/proto-form__blocked-1280.png) | ![](img/10-8m/flutter-form__blocked-1280.png) |
| form__edit-loading | ![](img/10-8m/proto-form__edit-loading-390.png) | ![](img/10-8m/flutter-form__edit-loading-390.png) | ![](img/10-8m/proto-form__edit-loading-1280.png) | ![](img/10-8m/flutter-form__edit-loading-1280.png) |
| form__edit | ![](img/10-8m/proto-form__edit-390.png) | ![](img/10-8m/flutter-form__edit-390.png) | ![](img/10-8m/proto-form__edit-1280.png) | ![](img/10-8m/flutter-form__edit-1280.png) |
| form__edit-dirty | ![](img/10-8m/proto-form__edit-dirty-390.png) | ![](img/10-8m/flutter-form__edit-dirty-390.png) | ![](img/10-8m/proto-form__edit-dirty-1280.png) | ![](img/10-8m/flutter-form__edit-dirty-1280.png) |
| form__edit-conflict | ![](img/10-8m/proto-form__edit-conflict-390.png) | ![](img/10-8m/flutter-form__edit-conflict-390.png) | ![](img/10-8m/proto-form__edit-conflict-1280.png) | ![](img/10-8m/flutter-form__edit-conflict-1280.png) |
| form__leave | ![](img/10-8m/proto-form__leave-390.png) | ![](img/10-8m/flutter-form__leave-390.png) | ![](img/10-8m/proto-form__leave-1280.png) | ![](img/10-8m/flutter-form__leave-1280.png) |
| duplicate__exact | ![](img/10-8m/proto-duplicate__exact-390.png) | ![](img/10-8m/flutter-duplicate__exact-390.png) | ![](img/10-8m/proto-duplicate__exact-1280.png) | ![](img/10-8m/flutter-duplicate__exact-1280.png) |
| duplicate__possible | ![](img/10-8m/proto-duplicate__possible-390.png) | ![](img/10-8m/flutter-duplicate__possible-390.png) | ![](img/10-8m/proto-duplicate__possible-1280.png) | ![](img/10-8m/flutter-duplicate__possible-1280.png) |
| picker__province | ![](img/10-8m/proto-picker__province-390.png) | ![](img/10-8m/flutter-picker__province-390.png) | ![](img/10-8m/proto-picker__province-1280.png) | ![](img/10-8m/flutter-picker__province-1280.png) |
| picker__province-selected | ![](img/10-8m/proto-picker__province-selected-390.png) | ![](img/10-8m/flutter-picker__province-selected-390.png) | ![](img/10-8m/proto-picker__province-selected-1280.png) | ![](img/10-8m/flutter-picker__province-selected-1280.png) |
| picker__province-empty | ![](img/10-8m/proto-picker__province-empty-390.png) | ![](img/10-8m/flutter-picker__province-empty-390.png) | ![](img/10-8m/proto-picker__province-empty-1280.png) | ![](img/10-8m/flutter-picker__province-empty-1280.png) |
| picker__ward | ![](img/10-8m/proto-picker__ward-390.png) | ![](img/10-8m/flutter-picker__ward-390.png) | ![](img/10-8m/proto-picker__ward-1280.png) | ![](img/10-8m/flutter-picker__ward-1280.png) |

## Code prototype (chép nguyên văn, token thay bằng giá trị)

### Hàm thuần dùng chung (đối chiếu Dart)

`app/form.js:22-88`

```js

/** PartnerCreateState.sections */
export function sections(type, edit) {
  if (type === 'person' || edit) return ['role', 'main', 'invoice', 'delivery', 'note'];
  return ['role', 'main', 'primaryContact', 'invoice', 'delivery', 'note'];
}

/** Tiêu đề mục (partner_create_form.dart _sections): số thứ tự 4 / 5 / 6 (cá nhân hoặc sửa) hay 5 / 6 / 7 (tạo tổ chức). */
export function sectionTitle(sec, type, edit) {
  const short = type === 'person' || edit;
  return {
    role: '2. Vai trò giao dịch',
    main: type === 'person' ? '3. Thông tin cá nhân' : '3. Thông tin tổ chức',
    primaryContact: '4. Người liên hệ chính',
    invoice: `${short ? 4 : 5}. Hóa đơn / thuế`,
    delivery: `${short ? 5 : 6}. Địa chỉ giao hàng`,
    note: `${short ? 6 : 7}. Ghi chú`,
  }[sec];
}

/** _PartnerFormViewState.build: tiêu đề. Lúc đang tải bản sửa, loại = fallbackPartnerType (luôn person ở PartnerCreatePage.edit). */
export function formTitle({ edit, type, loading }) {
  const t = loading ? 'person' : type;
  if (edit) return t === 'person' ? 'Chỉnh sửa cá nhân' : 'Chỉnh sửa tổ chức';
  return t === 'person' ? 'Tạo cá nhân' : 'Tạo tổ chức';
}

/** PartnerCreateState.canSubmit */
export function canSubmit(s) {
  if (s.blocked || s.loading || !s.roles.length) return false;
  if (s.edit && !s.dirty) return false;
  return s.type === 'person' ? !!(s.fullName.trim() && s.phone.trim()) : !!(s.organizationName.trim() && s.phone.trim());
}

/** VPhoneValidator.validate */
export function phoneError(value, required = false) {
  if (/[^0-9 ]/.test(value)) return 'Số điện thoại không hợp lệ';
  const digits = value.replace(/ /g, '');
  if (!digits) return required ? 'Vui lòng nhập số điện thoại' : null;
  return digits.length >= 9 && digits.length <= 11 ? null : 'Số điện thoại không hợp lệ';
}

/** _organizationInvoiceWarning (partner_invoice_section.dart) — chỉ tổ chức, chỉ cảnh báo (không chặn lưu). */
export function invoiceWarning({ type, taxCode = '', invoiceName = '', invoiceAddress = '' }) {
  if (type !== 'organization') return null;
  const missing = [];
  if (!taxCode.trim()) missing.push('MST');
  if (!invoiceName.trim()) missing.push('tên xuất hóa đơn');
  if (!invoiceAddress.trim()) missing.push('địa chỉ hóa đơn');
  if (!missing.length) return null;
  const join = missing.length === 1 ? missing[0] : missing.length === 2 ? `${missing[0]} và ${missing[1]}` : `${missing.slice(0, -1).join(', ')} và ${missing[missing.length - 1]}`;
  return `Thiếu ${join}. Vui lòng kiểm tra lại trước khi lưu.`;
}

/** _sections: chữ phụ bên phải khi mục đóng. */
export function sectionSummary(sec, s) {
  const nz = (x) => (x && x.trim() ? x.trim() : null);
  switch (sec) {
    case 'role': return s.roles.length === 2 ? 'KH & NCC' : s.roles.includes('customer') ? 'Khách hàng' : s.roles.includes('supplier') ? 'Nhà cung cấp' : null;
    case 'main': return s.type === 'person' ? nz(s.fullName) : nz(s.organizationName);
    case 'primaryContact': return s.primaryContactEnabled ? nz(s.primaryContactName) ?? 'Đã bật' : 'Tùy chọn';
    case 'invoice': return nz(s.taxCode);
    case 'delivery': return nz(s.deliveryProvince) ?? 'Tùy chọn';
    case 'note': return s.note.trim() ? 'Đã nhập' : 'Tùy chọn';
    default: return null;
  }
}
```


### iPhone

`app/form-mobile.js:1-130`

```js
// PT-05 Tạo / chỉnh sửa hồ sơ — bố cục iPhone "Một trang cuộn" (người dùng chọn qua /impeccable live, 2026-11-27).
// Giống hướng web (form-web.js): mọi mục mở sẵn thành thẻ trắng, nhãn "Bắt buộc" / "Tùy chọn" cạnh tiêu đề nhóm; ô nhập một cột.
// Bỏ thẻ khoá "1. Loại hồ sơ" (đưa lên dưới tiêu đề: "Loại hồ sơ: Cá nhân"), bỏ số mục, bỏ đóng / mở từng mục và hàng "Bỏ qua" | "Tiếp".
// "Địa chỉ giao hàng" và "Ghi chú" thu gọn ở cuối (mở khi đang chọn hoặc đã có dữ liệu). Chân dính: dòng "Cần có để lưu: …"
// (chỉ các mục còn thiếu) + "Hủy" | "Lưu & Xem" / "Lưu thay đổi", chừa vùng an toàn đáy 34. Nút ← là chevron 44.
// Chữ, nhãn, gợi ý, lỗi lấy đúng form.js. CSS: styles/form-mobile.css (tiền tố mfm-).
import { icon } from '../shared/icons.js';
import { banner, button, centerLoading, checkbox, chip, esc, field, input, select, textArea } from './ds.js';
import { canSubmit, filterProvinces, formTitle, invoiceWarning, sectionTitle, sections } from './form.js';
import { CAN_THO_WARDS } from './data.js';

const tf = (label, value, hint, { req = false, err = null } = {}) => field({ label, required: req, error: err, control: input({ value, hint, invalid: !!err }) });
const ta = (label, value, hint, { req = false } = {}) => field({ label, required: req, control: textArea({ value, hint, minLines: 3 }) });

/** _AdministrativeUnitTouchField (giống form.js) kèm nhãn ô thường. */
function unit(label, value, hint, ic, enabled = true) {
  const trail = value ? `<span class="t3-unit__clear" aria-label="Xóa lựa chọn">${icon('close')}</span>` : `<i class="t3-unit__chev">${icon('chevronDown')}</i>`;
  return `<div class="t3-field"><span class="t3-label">${esc(label)}</span><button type="button" class="t3-unit${value ? ' has-value' : ''}${enabled ? '' : ' is-disabled'}"${enabled ? '' : ' disabled'}><i class="t3-unit__lead">${icon(ic)}</i><span class="t3-unit__text">${esc(value || hint)}</span>${trail}</button></div>`;
}

const BODY = {
  role: (s) => `<p class="mfm-desc">Chọn vai trò giao dịch của hồ sơ này.</p><div class="t3-wrap">${chip('Khách hàng', { tone: s.roles.includes('customer') ? 'primary' : 'neutral' })}${chip('Nhà cung cấp', { tone: s.roles.includes('supplier') ? 'primary' : 'neutral' })}</div>
    ${s.errors.roles ? `<p class="t3-small t3-small--danger mfm-err">${esc(s.errors.roles)}</p>` : ''}`,
  main: (s) => {
    const e = s.errors;
    return s.type === 'person'
      ? [tf('Danh xưng', s.personTitle, 'Nhập danh xưng'), tf('Họ và tên', s.fullName, 'Nhập họ và tên', { req: true, err: e.fullName }),
        tf('Tên thường gọi', s.nickname, 'Nhập tên thường gọi'), tf('SĐT chính', s.phone, 'Nhập SĐT chính', { req: true, err: e.phone }),
        tf('SĐT phụ', s.secondaryPhone, 'Nhập SĐT phụ', { err: e.secondaryPhone }), tf('Email', s.email, 'Nhập email', { err: e.email })].join('')
      : [field({ label: 'Loại tổ chức', control: select({ value: s.organizationTypeLabel, hint: 'Chọn loại tổ chức' }) }),
        tf('Tên tổ chức', s.organizationName, 'Nhập tên tổ chức', { req: true, err: e.organizationName }),
        tf('Tên viết tắt', s.shortName, 'Nhập tên viết tắt'), tf('Tên quốc tế', s.internationalName, 'Nhập tên quốc tế'),
        tf('SĐT chính', s.phone, 'Nhập SĐT chính', { req: true, err: e.phone }), tf('Email', s.email, 'Nhập email', { err: e.email })].join('');
  },
  primaryContact: (s) => {
    const e = s.errors;
    const fields = s.primaryContactEnabled ? [
      tf('Danh xưng', s.primaryContactTitle, 'Nhập danh xưng'), tf('Họ và tên', s.primaryContactName, 'Nhập họ và tên', { req: true, err: e.primaryContactName }),
      tf('SĐT chính', s.primaryContactPhone, 'Nhập SĐT chính', { req: true, err: e.primaryContactPhone }), tf('SĐT phụ', '', 'Nhập SĐT phụ'),
      tf('Email', s.primaryContactEmail, 'Nhập email', { err: e.primaryContactEmail })].join('') : '';
    return `${checkbox('Thêm người liên hệ chính', s.primaryContactEnabled)}${fields}`;
  },
  invoice: (s) => {
    const org = s.type === 'organization';
    const warn = invoiceWarning(s);
    return `${warn ? banner('warning', warn) : ''}${[
      tf('Mã số thuế', s.taxCode, 'Nhập MST (10 số, 12 số hoặc 10-3 số)', { req: org, err: s.errors.taxCode }),
      tf('Tên xuất hóa đơn', s.invoiceName, 'Nhập tên xuất hóa đơn', { req: org }),
      tf('Email nhận hóa đơn', s.invoiceEmail, 'Nhập email nhận hóa đơn', { err: s.errors.invoiceEmail }),
      ta('Địa chỉ xuất hóa đơn', s.invoiceAddress, 'Nhập địa chỉ xuất hóa đơn', { req: org })].join('')}`;
  },
  delivery: (s) => [
    unit('Tỉnh / Thành phố', s.deliveryProvince, 'Chọn tỉnh / thành phố', 'mapPin'),
    unit('Xã / Phường', s.deliveryCommune, s.deliveryProvince ? 'Chọn xã / phường' : 'Chọn tỉnh / thành phố trước', 'building', !!s.deliveryProvince),
    ta('Địa chỉ chi tiết', s.deliveryAddress, 'Số nhà, tên đường...')].join(''),
  note: (s) => `<div class="t3-field"><span class="t3-label">Ghi chú nội bộ</span><div class="t3-note">${textArea({ value: s.note, minLines: 4 })}<span class="t3-note__count">${s.note.length}/500</span></div></div>`,
};

/** Nhãn nhóm: vai trò + thông tin chính bắt buộc; người liên hệ, giao hàng, ghi chú tùy chọn; hóa đơn tùy chọn với cá nhân (tổ chức: không nhãn, có * từng ô). */
function tag(s, sec) {
  if (sec === 'role' || sec === 'main') return '<span class="mfm-tag is-req">Bắt buộc</span>';
  if (sec === 'invoice' && s.type === 'organization') return '';
  return '<span class="mfm-tag">Tùy chọn</span>';
}
const name = (s, sec) => sectionTitle(sec, s.type, s.edit).replace(/^\d+\.\s*/, '');
const COLLAPSIBLE = new Set(['delivery', 'note']);
const hasData = (s, sec) => (sec === 'delivery' ? !!(s.deliveryProvince || s.deliveryAddress.trim()) : !!s.note.trim());

function group(s, sec) {
  if (COLLAPSIBLE.has(sec) && s.active !== sec && !hasData(s, sec)) {
    return `<button type="button" class="mfm-more" aria-expanded="false"><span><b>${esc(name(s, sec))}</b><small>Tùy chọn</small></span>${icon('chevronDown')}</button>`;
  }
  return `<section class="mfm-grp"><div class="mfm-gh"><h2>${esc(name(s, sec))}</h2>${tag(s, sec)}</div><div class="mfm-card">${BODY[sec](s)}</div></section>`;
}

/** Dòng nhắc trên hàng nút: còn thiếu gì để lưu; sửa mà chưa đổi → "Chưa có thay đổi để lưu."; đủ → không hiện. */
function needLine(s) {
  if (s.blocked) return '';
  if (s.edit && !s.dirty) return `<p class="mfm-need">${icon('info')}<span>Chưa có thay đổi để lưu.</span></p>`;
  const person = s.type === 'person';
  const miss = [
    !s.roles.length && 'vai trò',
    !(person ? s.fullName : s.organizationName).trim() && (person ? 'họ và tên' : 'tên tổ chức'),
    !s.phone.trim() && 'SĐT chính',
  ].filter(Boolean);
  return miss.length ? `<p class="mfm-need">${icon('info')}<span>Cần có để lưu: ${esc(miss.join(', '))}</span></p>` : '';
}

/** PartnerCreatePage khổ iPhone. */
export function formPageMobile(s) {
  const head = `<header class="mfm-bar"><button type="button" class="mfm-back" aria-label="Quay lại">${icon('chevronLeft')}</button><div class="mfm-titles"><h1>${esc(formTitle(s))}</h1>${s.loading ? '' : `<p>Loại hồ sơ: ${s.type === 'person' ? 'Cá nhân' : 'Tổ chức'}</p>`}</div></header>`;
  if (s.loading) return `<div class="t3-page mfm">${head}<div class="t3-body">${centerLoading({ material: true })}</div></div>`;
  const canPress = canSubmit(s) && !s.blocked && !s.submitting;
  const secs = sections(s.type, s.edit);
  const open = secs.filter((sec) => !(COLLAPSIBLE.has(sec) && s.active !== sec && !hasData(s, sec))).map((sec) => group(s, sec)).join('');
  const folded = secs.filter((sec) => COLLAPSIBLE.has(sec) && s.active !== sec && !hasData(s, sec)).map((sec) => group(s, sec)).join('');
  return `<div class="t3-page mfm">${head}
    <div class="mfm-scroll"${s.scrollTo ? ` data-scroll-to="${s.scrollTo}"` : ''}>${s.generalError ? banner('error', s.generalError) : ''}${open}${folded ? `<div class="mfm-folded">${folded}</div>` : ''}</div>
    <footer class="mfm-foot">${needLine(s)}<div class="mfm-btns">${button('Hủy', { variant: 'secondary', full: true, disabled: s.submitting })}${button(s.edit ? 'Lưu thay đổi' : 'Lưu & Xem', { full: true, loading: s.submitting, disabled: !canPress })}</div></footer>
  </div>`;
}

/**
 * PT-06 Khu vực hành chính khổ iPhone "Hai tab + danh sách gọn" (chọn qua /impeccable live 2026-11-27). Cao 75% màn.
 * Đầu sheet tiêu đề 18/700 + nút Đóng 44; ô tìm; hai tab gạch chân "Tỉnh / thành phố" | "Xã / phường" (tab xã tắt tới khi có tỉnh;
 * tab đã chọn hiện tên dưới nhãn); danh sách dòng 52 không icon, kẻ mảnh, "N xã/phường" canh phải; dòng đang chọn nền brand + ✓.
 * Thứ tự và lọc giữ đúng filterProvinces (form.js). p: { tab, province, ward, query }.
 */
export function pickerSheetMobile(p, screenHeight) {
  const height = Math.round(screenHeight * 0.75);
  const hint = p.tab === 0 ? 'Tìm kiếm tỉnh, thành phố...' : `Tìm kiếm xã, phường tại ${p.province || ''}...`;
  const clear = p.query ? `<button type="button" class="mpk-clear" aria-label="Xóa từ khóa">${icon('close')}</button>` : '';
  const tab = (label, value, active, enabled) => `<button type="button" role="tab" aria-selected="${active}"${enabled ? '' : ' disabled'}><span>${esc(label)}</span>${value ? `<small>${esc(value)}</small>` : ''}</button>`;
  const row = (name, sub, sel) => `<li><button type="button" class="mpk-row${sel ? ' is-selected' : ''}"${sel ? ' aria-current="true"' : ''}><span>${esc(name)}</span>${sub ? `<small>${esc(sub)}</small>` : ''}${sel ? `<i>${icon('check')}</i>` : ''}</button></li>`;
  let list;
  if (p.tab === 0) {
    const items = filterProvinces(p.query);
    list = items.length
      ? `<ul class="mpk-list">${items.map(([n, c]) => row(n, `${c} xã/phường`, n === p.province)).join('')}</ul>`
      : `<div class="mpk-empty">${icon('searchOff')}<b>Không tìm thấy tỉnh / thành phố</b>${p.query ? `<span>Không có kết quả nào khớp với "${esc(p.query)}"</span>` : ''}</div>`;
  } else {
    list = `<ul class="mpk-list">${CAN_THO_WARDS.map((n) => row(n, '', n === p.ward)).join('')}</ul>`;
  }
  return `<div class="mpk" style="height:${height}px">
    <header class="mpk-head"><h2>Khu vực hành chính</h2><button type="button" class="mpk-x" aria-label="Đóng">${icon('close')}</button></header>
    <div class="mpk-searchrow"><label class="mpk-search">${icon('search')}<input type="search" value="${esc(p.query || '')}" placeholder="${esc(hint)}" aria-label="${esc(hint)}">${clear}</label></div>
    <div class="mpk-tabs" role="tablist">${tab('Tỉnh / thành phố', p.province, p.tab === 0, true)}${tab('Xã / phường', p.ward, p.tab === 1, !!p.province)}</div>
    ${list}
  </div>`;
}
```

`styles/form-mobile.css:1-65`

```css
/* PT-05 Tạo / sửa hồ sơ — iPhone "Một trang cuộn" (app/form-mobile.js). Token Mosaic, tiền tố mfm-. */
.mfm { background: #F6F8F9 /*surface-canvas*/; }
.mfm button { font-family: inherit; cursor: pointer; }
.mfm :focus-visible { outline: 2px solid #2F7A3A /*focus-ring*/; outline-offset: 2px; }
.mfm h1, .mfm h2 { margin: 0; }

.mfm-bar { flex: 0 0 auto; display: flex; align-items: center; gap: 4px; min-height: 56px; padding: 6px 8px 6px 4px; background: #FFFFFF /*surface-default*/; border-bottom: 1px solid #E5E8EB /*border-default*/; }
.mfm-back { display: grid; place-items: center; width: 44px; height: 44px; padding: 0; border: 0; border-radius: 999px /*radius-pill*/; background: transparent; color: #0E1116 /*text-primary*/; font-size: 24px; }
.mfm-titles { flex: 1; min-width: 0; }
.mfm-titles h1 { overflow: hidden; text-overflow: ellipsis; white-space: nowrap; font-size: 18px /*fs-h3*/; line-height: 26px; font-weight: 700; color: #0E1116 /*text-primary*/; }
.mfm-titles p { margin: 0; font-size: 12px /*fs-xs*/; line-height: 18px; font-weight: 600; color: #4A535E /*text-secondary*/; }

.mfm-scroll { flex: 1; min-height: 0; overflow-y: auto; display: flex; flex-direction: column; gap: 20px; padding: 16px; }
.mfm-gh { display: flex; align-items: center; justify-content: space-between; gap: 8px; margin: 0 4px 8px; }
.mfm-gh h2 { font-size: 15px; line-height: 22px; font-weight: 700; color: #0E1116 /*text-primary*/; }
.mfm-tag { flex: 0 0 auto; padding: 0 8px; border-radius: 999px /*radius-pill*/; background: #F1F3F5 /*neutral-150*/; font-size: 12px /*fs-xs*/; line-height: 18px; font-weight: 600; color: #4A535E /*text-secondary*/; }
.mfm-tag.is-req { background: #EBF4EE /*surface-brand*/; color: #26612F /*text-brand*/; }
.mfm-card { display: flex; flex-direction: column; gap: 16px; padding: 16px; border: 1px solid #D0D5DA /*border-strong*/; border-radius: 12px /*radius-card*/; background: #FFFFFF /*surface-default*/; }
.mfm-desc { margin: 0 0 -4px; font-size: 13px /*fs-sm*/; line-height: 20px; font-weight: 500; color: #4A535E /*text-secondary*/; }
.mfm-err { margin: -8px 0 0; }

.mfm-folded { display: flex; flex-direction: column; gap: 8px; }
.mfm-more { display: flex; align-items: center; width: 100%; min-height: 56px; padding: 0 16px; border: 1px solid #D0D5DA /*border-strong*/; border-radius: 12px /*radius-card*/; background: #FFFFFF /*surface-default*/; text-align: left; font-size: 20px; color: #6B7480 /*icon-secondary*/; }
.mfm-more span { flex: 1; display: flex; flex-direction: column; }
.mfm-more b { font-size: 15px; line-height: 22px; font-weight: 700; color: #0E1116 /*text-primary*/; }
.mfm-more small { font-size: 13px /*fs-sm*/; line-height: 18px; font-weight: 500; color: #4A535E /*text-secondary*/; }

.mfm-foot { flex: 0 0 auto; padding: 12px 16px 34px; background: #FFFFFF /*surface-default*/; border-top: 1px solid #E5E8EB /*border-default*/; }
.mfm-need { display: flex; align-items: center; gap: 6px; margin: 0 0 10px; font-size: 13px /*fs-sm*/; line-height: 20px; font-weight: 500; color: #4A535E /*text-secondary*/; }
.mfm-need .icon { flex: 0 0 auto; font-size: 16px; }
.mfm-btns { display: grid; grid-template-columns: 1fr 1fr; gap: 12px; }

/* PT-06 Khu vực hành chính (pickerSheetMobile) */
.mpk { display: flex; flex-direction: column; min-height: 0; }
.mpk button { font-family: inherit; cursor: pointer; }
.mpk :focus-visible { outline: 2px solid #2F7A3A /*focus-ring*/; outline-offset: -2px; }
.mpk-head { display: flex; align-items: center; justify-content: space-between; padding: 0 8px 4px 16px; }
.mpk-head h2 { margin: 0; font-size: 18px /*fs-h3*/; line-height: 26px; font-weight: 700; color: #0E1116 /*text-primary*/; }
.mpk-x { display: grid; place-items: center; width: 44px; height: 44px; padding: 0; border: 0; border-radius: 999px /*radius-pill*/; background: transparent; color: #4A535E /*text-secondary*/; font-size: 22px; }
.mpk-searchrow { padding: 4px 16px 8px; }
.mpk-search { display: flex; align-items: center; gap: 6px; height: 44px; padding: 0 12px; border: 1px solid #868E98 /*border-input*/; border-radius: 8px /*radius-input*/; background: #FFFFFF /*surface-default*/; color: #4A535E /*text-secondary*/; font-size: 20px; }
.mpk-search:focus-within { border-color: #2F7A3A /*action-primary-default*/; box-shadow: 0 0 0 3px #EBF4EE /*surface-success*/; }
.mpk-search input { flex: 1; min-width: 0; padding: 0; border: 0; outline: 0; background: transparent; font: inherit; font-size: 14px /*fs-md*/; font-weight: 500; color: #0E1116 /*text-primary*/; }
.mpk-search input::placeholder { color: #6B7480 /*text-muted*/; opacity: 1; }
.mpk-search input::-webkit-search-cancel-button { display: none; }
.mpk-clear { display: grid; place-items: center; width: 40px; height: 40px; margin-right: -12px; padding: 0; border: 0; border-radius: 999px /*radius-pill*/; background: transparent; color: #4A535E /*text-secondary*/; font-size: 18px; }
.mpk-tabs { display: grid; grid-template-columns: 1fr 1fr; border-bottom: 1px solid #E5E8EB /*border-default*/; }
.mpk-tabs button { position: relative; display: flex; flex-direction: column; align-items: center; justify-content: center; min-height: 44px; padding: 4px 8px; border: 0; background: transparent; font-size: 14px /*fs-md*/; line-height: 20px; font-weight: 600; color: #4A535E /*text-secondary*/; }
.mpk-tabs button small { max-width: 100%; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; font-size: 12px /*fs-xs*/; line-height: 16px; font-weight: 500; color: #4A535E /*text-secondary*/; }
.mpk-tabs button:disabled { opacity: 0.4 /*opacity-disabled*/; cursor: default; }
.mpk-tabs button[aria-selected="true"] { color: #26612F /*text-brand*/; font-weight: 700; }
.mpk-tabs button[aria-selected="true"]::after { content: ""; position: absolute; left: 16px; right: 16px; bottom: -1px; height: 2px; border-radius: 2px; background: #2F7A3A /*action-primary-default*/; }
.mpk-list { flex: 1; min-height: 0; overflow-y: auto; margin: 0; padding: 0; list-style: none; }
.mpk-list li + li .mpk-row { box-shadow: inset 0 1px 0 #E5E8EB /*border-default*/; }
.mpk-row { display: flex; align-items: center; gap: 12px; width: 100%; min-height: 52px; padding: 0 16px; border: 0; background: transparent; text-align: left; }
.mpk-row:active { background: #F8FAFB /*neutral-50*/; }
.mpk-row > span { flex: 1; min-width: 0; font-size: 15px; line-height: 22px; font-weight: 500; color: #0E1116 /*text-primary*/; }
.mpk-row small { flex: 0 0 auto; font-size: 13px /*fs-sm*/; line-height: 20px; font-weight: 500; color: #6B7480 /*text-muted*/; font-variant-numeric: tabular-nums; }
.mpk-row.is-selected { background: #EBF4EE /*surface-brand*/; }
.mpk-row.is-selected > span { font-weight: 700; color: #26612F /*text-brand*/; }
.mpk-row.is-selected small { color: #4A535E /*text-secondary*/; }
.mpk-row i { display: grid; font-size: 20px; color: #2F7A3A /*action-primary-default*/; }
.mpk-empty { flex: 1; display: flex; flex-direction: column; align-items: center; justify-content: center; gap: 8px; padding: 24px 32px 64px; text-align: center; font-size: 32px; color: #4A535E /*text-secondary*/; }
.mpk-empty b { font-size: 14px /*fs-md*/; line-height: 22px; font-weight: 700; color: #0E1116 /*text-primary*/; }
.mpk-empty span { font-size: 13px /*fs-sm*/; line-height: 20px; font-weight: 500; }
```


### Rule `t3.css` dùng chung mà code trên dùng (không có widget DS tương ứng)

`styles/t3.css:13-16`

```css
.t3-page { position: relative; flex: 1; min-height: 0; display: flex; flex-direction: column; background: #F6F8F9 /*surface-canvas*/; }
.t3-page button { font-family: inherit; }
.t3-page :focus-visible { outline: 2px solid #2F7A3A /*focus-ring*/; outline-offset: 2px; }
.t3-body { flex: 1; min-height: 0; display: flex; flex-direction: column; }
```

`styles/t3.css:22-22`

```css
.t3-wrap { display: flex; flex-wrap: wrap; gap: 8px /*space-2*/; }
```

`styles/t3.css:27-28`

```css
.t3-small { margin: 0; font-size: 13px /*fs-sm*/; line-height: 20px; font-weight: 500; color: #4A535E /*text-secondary*/; }
.t3-small--danger { color: #B53232 /*text-danger*/; }
```

`styles/t3.css:76-78`

```css
.t3-field { display: flex; flex-direction: column; }
.t3-label { margin-bottom: 8px; font-size: 14px /*fs-md*/; line-height: 20px; font-weight: 600; color: #0E1116 /*text-primary*/; }
.t3-label i { font-style: normal; color: #B53232 /*text-danger*/; }
```

`styles/t3.css:256-265`

```css
.t3-note { position: relative; }
.t3-note__count { position: absolute; right: 12px; bottom: 10px; font-size: 12px /*fs-xs*/; line-height: 18px; font-weight: 600; color: #6B7480 /*text-muted*/; pointer-events: none; }
/* _AdministrativeUnitTouchField: 44, đệm 12, viền borderStrong, icon 18, chữ 14 */
.t3-unit { display: flex; align-items: center; gap: 8px; width: 100%; height: 44px; padding: 0 12px; border: 1px solid #D0D5DA /*border-strong*/; border-radius: 8px /*radius-input*/; background: #FFFFFF /*surface-default*/; color: #4A535E /*text-secondary*/; text-align: left; cursor: pointer; }
.t3-unit__lead { display: grid; font-size: 18px; }
.t3-unit__text { flex: 1; min-width: 0; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; font-size: 14px /*fs-md*/; font-weight: 400; }
.t3-unit.has-value .t3-unit__text { font-weight: 600; color: #0E1116 /*text-primary*/; }
.t3-unit__clear { display: grid; place-items: center; width: 28px; height: 28px; margin-right: -6px; font-size: 16px; }
.t3-unit__chev { display: grid; font-size: 20px; }
.t3-unit.is-disabled { background: rgb(246 248 249 / .5); border-color: rgb(229 232 235 / .5); color: #6B7480 /*text-muted*/; cursor: default; }
```


Sheet giữ nguyên Flutter (chỉ thêm `›` ở thẻ khớp — Q10):

`app/form.js:223-240`

```js
export function duplicateSheet(level, matches) {
  const exact = level === 'exact';
  const matchCard = (m) => card(`<div class="t3-dupmatch">${iconBox({ ic: m.type === 'person' ? 'user' : 'building', size: 40, cls: 't3-ibox--brand' })}<div><b>${esc(m.name)}</b>${m.value ? `${gap(4)}<span>${esc(m.value)}</span>` : ''}</div></div>`, { pad: false, cls: 't3-card--p12' });
  const btns = exact
    ? `${button('Đi đến hồ sơ', { full: true })}${gap(8)}${button('Quay lại', { variant: 'secondary', full: true })}`
    : `${button('Tiếp tục tạo mới', { full: true })}${gap(8)}${button('Xem chi tiết', { variant: 'secondary', full: true })}`;
  return `<div class="t3-dup">
    ${iconBox({ ic: 'alert', size: 48, iconSize: 24, circle: true, cls: exact ? 't3-ibox--danger' : 't3-ibox--warning' })}${gap(12)}
    <h2 class="t3-dup__title">${exact ? 'Trùng khớp hoàn toàn' : 'Có thể là hồ sơ trùng'}</h2>${gap(8)}
    <p class="t3-dup__desc">${exact ? 'Đã tồn tại hồ sơ trùng khớp hoàn toàn. Không thể tạo mới.' : 'Tìm thấy các hồ sơ có thông tin tương tự. Vui lòng kiểm tra trước khi tạo mới.'}</p>${gap(16)}
    <div class="t3-dup__list">${matches.map((m) => `${matchCard(m)}${gap(8)}`).join('')}</div>${gap(8)}
    ${btns}
  </div>`;
}

/** _PartnerLeaveFormSheet (title "Rời khỏi màn hình?"): đệm 16 / 12 / 16 / 16; câu bodyDefault textSecondary; khe 24; hai nút. */
export const leaveSheet = () => `<div class="t3-leave"><p class="t3-body2">Những thay đổi chưa lưu sẽ bị mất.</p>${gap(24)}<div class="t3-grid2">${button('Ở lại chỉnh sửa', { variant: 'secondary', full: true })}${button('Rời khỏi', { tone: 'danger', full: true })}</div></div>`;

```


### Web

`app/form-web.js:1-182`

```js
// PT-05 Tạo / chỉnh sửa hồ sơ — bố cục web ≥ 1024 "Form + cột tóm tắt" (người dùng chọn qua /impeccable live, 2026-11-27).
// Mọi mục mở sẵn thành thẻ trắng, ô nhập xếp 2 cột; cột phải 300 dính: tên hồ sơ + vai trò, "Cần có để lưu" (✓ khi đã đủ),
// nút "Lưu & Xem" / "Lưu thay đổi" + "Hủy". Lệch so với Flutter: bỏ đóng / mở từng mục và hàng "Bỏ qua" | "Tiếp".
// Chữ, nhãn, gợi ý, lỗi lấy đúng form.js. iPhone giữ formPage của form.js. CSS: styles/form-web.css (tiền tố wfm-).
import { icon } from '../shared/icons.js';
import {
  appBar, banner, button, centerLoading, checkbox, chip, esc, field, iconBox, input, select, textArea,
} from './ds.js';
import { alertDialogWeb } from './detail-web.js';
import { canSubmit, filterProvinces, formTitle, invoiceWarning, sectionTitle, sections } from './form.js';
import { CAN_THO_WARDS } from './data.js';

const tf = (label, value, hint, { req = false, err = null } = {}) => field({ label, required: req, error: err, control: input({ value, hint, invalid: !!err }) });
const ta = (label, value, hint, { req = false } = {}) => field({ label, required: req, control: textArea({ value, hint, minLines: 3 }) });
const grid = (...cells) => `<div class="wfm-grid">${cells.join('')}</div>`;
const wide = (x) => `<div class="wfm-wide">${x}</div>`;

function unit(label, value, hint, ic, enabled = true) {
  const trail = value ? `<span class="t3-unit__clear" aria-label="Xóa lựa chọn">${icon('close')}</span>` : `<i class="t3-unit__chev">${icon('chevronDown')}</i>`;
  return `<div class="t3-field"><span class="t3-label">${esc(label)}</span><button type="button" class="t3-unit${value ? ' has-value' : ''}${enabled ? '' : ' is-disabled'}"${enabled ? '' : ' disabled'}><i class="t3-unit__lead">${icon(ic)}</i><span class="t3-unit__text">${esc(value || hint)}</span>${trail}</button></div>`;
}

// ---------------------------------------------------------------- thân từng mục

const BODY = {
  role: (s) => `<div class="t3-wrap">${chip('Khách hàng', { tone: s.roles.includes('customer') ? 'primary' : 'neutral' })}${chip('Nhà cung cấp', { tone: s.roles.includes('supplier') ? 'primary' : 'neutral' })}</div>
    ${s.errors.roles ? `<p class="t3-small t3-small--danger wfm-err">${esc(s.errors.roles)}</p>` : ''}`,
  main: (s) => {
    const e = s.errors;
    return s.type === 'person'
      ? grid(tf('Danh xưng', s.personTitle, 'Nhập danh xưng'), tf('Họ và tên', s.fullName, 'Nhập họ và tên', { req: true, err: e.fullName }),
        tf('Tên thường gọi', s.nickname, 'Nhập tên thường gọi'), tf('SĐT chính', s.phone, 'Nhập SĐT chính', { req: true, err: e.phone }),
        tf('SĐT phụ', s.secondaryPhone, 'Nhập SĐT phụ', { err: e.secondaryPhone }), tf('Email', s.email, 'Nhập email', { err: e.email }))
      : grid(field({ label: 'Loại tổ chức', control: select({ value: s.organizationTypeLabel, hint: 'Chọn loại tổ chức' }) }),
        tf('Tên tổ chức', s.organizationName, 'Nhập tên tổ chức', { req: true, err: e.organizationName }),
        tf('Tên viết tắt', s.shortName, 'Nhập tên viết tắt'), tf('Tên quốc tế', s.internationalName, 'Nhập tên quốc tế'),
        tf('SĐT chính', s.phone, 'Nhập SĐT chính', { req: true, err: e.phone }), tf('Email', s.email, 'Nhập email', { err: e.email }));
  },
  primaryContact: (s) => {
    const e = s.errors;
    const fields = s.primaryContactEnabled ? `<div class="wfm-sub">${grid(
      tf('Danh xưng', s.primaryContactTitle, 'Nhập danh xưng'), tf('Họ và tên', s.primaryContactName, 'Nhập họ và tên', { req: true, err: e.primaryContactName }),
      tf('SĐT chính', s.primaryContactPhone, 'Nhập SĐT chính', { req: true, err: e.primaryContactPhone }), tf('SĐT phụ', '', 'Nhập SĐT phụ'),
      wide(tf('Email', s.primaryContactEmail, 'Nhập email', { err: e.primaryContactEmail })),
    )}</div>` : '';
    return `${checkbox('Thêm người liên hệ chính', s.primaryContactEnabled)}${fields}`;
  },
  invoice: (s) => {
    const org = s.type === 'organization';
    const warn = invoiceWarning(s);
    return `${warn ? `<div class="wfm-warn">${banner('warning', warn)}</div>` : ''}${grid(
      tf('Mã số thuế', s.taxCode, 'Nhập MST (10 số, 12 số hoặc 10-3 số)', { req: org, err: s.errors.taxCode }),
      tf('Tên xuất hóa đơn', s.invoiceName, 'Nhập tên xuất hóa đơn', { req: org }),
      wide(tf('Email nhận hóa đơn', s.invoiceEmail, 'Nhập email nhận hóa đơn', { err: s.errors.invoiceEmail })),
      wide(ta('Địa chỉ xuất hóa đơn', s.invoiceAddress, 'Nhập địa chỉ xuất hóa đơn', { req: org })),
    )}`;
  },
  delivery: (s) => grid(
    unit('Tỉnh / Thành phố', s.deliveryProvince, 'Chọn tỉnh / thành phố', 'mapPin'),
    unit('Xã / Phường', s.deliveryCommune, s.deliveryProvince ? 'Chọn xã / phường' : 'Chọn tỉnh / thành phố trước', 'building', !!s.deliveryProvince),
    wide(ta('Địa chỉ chi tiết', s.deliveryAddress, 'Số nhà, tên đường...')),
  ),
  note: (s) => `<div class="t3-field"><span class="t3-label">Ghi chú nội bộ</span><div class="t3-note">${textArea({ value: s.note, minLines: 4 })}<span class="t3-note__count">${s.note.length}/500</span></div></div>`,
};
const DESC = { role: 'Chọn vai trò giao dịch của hồ sơ này.' };
const REQ = new Set(['role', 'main']);
const OPT = new Set(['primaryContact', 'delivery', 'note']);

function card(s, sec) {
  const [n, ...rest] = sectionTitle(sec, s.type, s.edit).split('. ');
  const tag = REQ.has(sec) ? '<span class="wfm-req">Bắt buộc</span>' : OPT.has(sec) ? '<span class="wfm-opt">Tùy chọn</span>' : '';
  return `<section class="wfm-card"><header class="wfm-card__head"><h2><span class="wfm-n">${esc(n)}</span>${esc(rest.join('. '))}</h2>${tag}</header>
    ${DESC[sec] ? `<p class="wfm-desc">${esc(DESC[sec])}</p>` : ''}${BODY[sec](s)}</section>`;
}

// ---------------------------------------------------------------- cột tóm tắt

const roleText = (r) => (r.length === 2 ? 'KH & NCC' : r.includes('customer') ? 'Khách hàng' : r.includes('supplier') ? 'Nhà cung cấp' : 'Chưa có vai trò');

function summary(s) {
  const person = s.type === 'person';
  const name = (person ? s.fullName : s.organizationName).trim() || (person ? 'Cá nhân mới' : 'Tổ chức mới');
  const need = [
    ['Vai trò giao dịch', s.roles.length > 0],
    [person ? 'Họ và tên' : 'Tên tổ chức', !!(person ? s.fullName : s.organizationName).trim()],
    ['SĐT chính', !!s.phone.trim()],
  ];
  const canPress = canSubmit(s) && !s.blocked && !s.submitting;
  const unchanged = s.edit && !s.dirty ? '<p class="wfm-sum__note">Chưa có thay đổi để lưu.</p>' : '';
  return `<aside class="wfm-side"><div class="wfm-sum">
    <div class="wfm-sum__who"><span class="wfm-av">${icon(person ? 'user' : 'building')}</span><div><b>${esc(name)}</b><small>${esc(roleText(s.roles))}</small></div></div>
    <h3>Cần có để lưu</h3>
    <ul class="wfm-check">${need.map(([l, ok]) => `<li class="${ok ? 'is-ok' : ''}"><i>${ok ? icon('check') : ''}</i>${esc(l)}</li>`).join('')}</ul>
    ${unchanged}
    <div class="wfm-sum__acts">${button(s.edit ? 'Lưu thay đổi' : 'Lưu & Xem', { full: true, loading: s.submitting, disabled: !canPress })}${button('Hủy', { variant: 'tertiary', full: true, disabled: s.submitting })}</div>
  </div></aside>`;
}

// ---------------------------------------------------------------- trang

export function formPageWeb(s) {
  // Đầu trang kiểu mới (như hồ sơ / người liên hệ): đường dẫn quay lại + tiêu đề lớn.
  const head = `<header class="wcn-head"><nav class="wcn-crumb"><button type="button">${icon('chevronLeft')}${s.edit ? 'Hồ sơ KH &amp; NCC' : 'KH &amp; NCC'}</button></nav><h1>${esc(formTitle(s))}</h1></header>`;
  if (s.loading) return `<div class="t3-page wcn">${head}<div class="t3-body">${centerLoading({ material: true })}</div></div>`;
  const locked = `<section class="wfm-card wfm-card--lock"><header class="wfm-card__head"><h2><span class="wfm-n">1</span>Loại hồ sơ</h2><span class="wfm-locktag">${icon('lock')}${s.type === 'person' ? 'Cá nhân' : 'Tổ chức'}</span></header></section>`;
  const err = s.generalError ? banner('error', s.generalError) : '';
  const cards = sections(s.type, s.edit).map((sec) => card(s, sec)).join('');
  return `<div class="t3-page wcn">${head}
    <div class="t3-body wfm"><div class="wfm-scroll"${s.scrollTo ? ` data-scroll-to="${s.scrollTo}"` : ''}><div class="wfm-cols">
      <div class="wfm-stack">${err}${locked}${cards}</div>
      ${summary(s)}
    </div></div></div>
  </div>`;
}

// ---------------------------------------------------------------- PT-04 Trùng hồ sơ (hộp thoại web) — so sánh "Bạn đang nhập" | "Hồ sơ đã có"
// (chọn qua /impeccable live, 2026-11-27). Hộp 600; trường trùng tô đỏ + nhãn "Trùng"; nút canh phải.
// Thêm so với Flutter: cột "Bạn đang nhập" (lấy từ form đang nhập). iPhone giữ duplicateSheet (form.js).
const HIT_KEY = { SĐT: 'phone', Tên: 'name', Email: 'email' };

export function duplicateDialogWeb(level, matches, s) {
  const exact = level === 'exact';
  const person = s.type === 'person';
  const mine = [['name', person ? 'Họ và tên' : 'Tên tổ chức', person ? s.fullName : s.organizationName], ['phone', 'SĐT chính', s.phone], ['email', 'Email', s.email]];
  const hits = new Set(matches.map((m) => HIT_KEY[m.value.split(':')[0]]));
  const kv = (label, value, hit, mono = false) => `<div class="wdp-kv${hit ? ' is-hit' : ''}"><dt>${esc(label)}</dt><dd>${value ? (mono ? `<span class="wdp-mono">${esc(value)}</span>` : esc(value)) : '<span class="wdp-dash">—</span>'}${hit ? `<em>${icon('alert')}Trùng</em>` : ''}</dd></div>`;
  const left = mine.map(([k, l, v]) => kv(l, v, hits.has(k), k === 'phone')).join('');
  const have = matches.map((m) => {
    const [f, ...rest] = m.value.split(': ');
    const key = HIT_KEY[f];
    const label = key === 'name' ? (m.type === 'person' ? 'Họ và tên' : 'Tên tổ chức') : key === 'phone' ? 'SĐT chính' : f;
    return `<div class="wdp-rec"><b>${icon(m.type === 'person' ? 'user' : 'building')}${esc(m.name)}</b><dl>${kv(label, rest.join(': '), true, key === 'phone')}</dl></div>`;
  }).join('');
  const btns = exact
    ? `${button('Quay lại', { variant: 'secondary' })}${button('Đi đến hồ sơ')}`
    : `${button('Xem chi tiết', { variant: 'secondary' })}${button('Tiếp tục tạo mới')}`;
  const title = exact ? 'Trùng khớp hoàn toàn' : 'Có thể là hồ sơ trùng';
  return `<div class="sh-scrim sh-scrim--dialog"><section class="t3-dialog wdp" role="dialog" aria-modal="true" aria-label="${title}">
    <header class="wdp-head"><span class="wdp-ic${exact ? '' : ' wdp-ic--warn'}">${icon('alert')}</span><div><h2>${title}</h2>
      <p>${exact ? 'Đã tồn tại hồ sơ trùng khớp hoàn toàn. Không thể tạo mới.' : 'Tìm thấy các hồ sơ có thông tin tương tự. Vui lòng kiểm tra trước khi tạo mới.'}</p></div>
      <button type="button" class="wpc-x" aria-label="Đóng">${icon('close')}</button></header>
    <div class="wdp-cmp">
      <section><h3>Bạn đang nhập</h3><dl>${left}</dl></section>
      <section class="wdp-cmp__have"><h3>Hồ sơ đã có${matches.length > 1 ? ` (${matches.length})` : ''}</h3>${have}</section>
    </div>
    <footer class="wdp-foot">${btns}</footer>
  </section></div>`;
}

// ---------------------------------------------------------------- PT-06 Khu vực hành chính (hộp thoại web) — lưới 2 cột gọn
// (chọn qua /impeccable live, 2026-11-27). Hộp 640, cao 600; một nút Đóng (sửa lỗi hai nút chồng); ô tìm + hai bước trên cùng;
// danh sách tỉnh / xã xếp 2 cột. p: { tab, province, ward, query }. iPhone giữ pickerSheet (form.js).
export function pickerDialogWeb(p) {
  const step = (n, title, sub, { active, done, enabled = true }) => `<button type="button" role="tab" aria-selected="${active}"${enabled ? '' : ' disabled'} class="${done && !active ? 'is-done' : ''}"><span>${done && !active ? icon('check') : n}</span><b>${esc(title)}</b>${sub ? `<small>${esc(sub)}</small>` : ''}</button>`;
  const hint = p.tab === 0 ? 'Tìm kiếm tỉnh, thành phố...' : `Tìm kiếm xã, phường tại ${p.province || ''}...`;
  const cell = (name, sub, sel) => `<li><button type="button" class="wpk-cell${sel ? ' is-selected' : ''}"${sel ? ' aria-current="true"' : ''}><span>${esc(name)}</span>${sub ? `<small>${esc(sub)}</small>` : ''}${sel ? `<i>${icon('checkCircle')}</i>` : ''}</button></li>`;
  let list;
  if (p.tab === 0) {
    const items = filterProvinces(p.query);
    list = items.length
      ? `<ul class="wpk-grid">${items.map(([n, c]) => cell(n, `${c} xã/phường`, n === p.province)).join('')}</ul>`
      : `<div class="wpk-empty">${icon('searchOff')}<b>Không tìm thấy tỉnh / thành phố</b>${p.query ? `<span>Không có kết quả nào khớp với "${esc(p.query)}"</span>` : ''}</div>`;
  } else {
    list = `<ul class="wpk-grid">${CAN_THO_WARDS.map((n) => cell(n, '', n === p.ward)).join('')}</ul>`;
  }
  const clear = p.query ? `<button type="button" class="wpk-clear" aria-label="Xóa từ khóa">${icon('close')}</button>` : '';
  return `<div class="sh-scrim sh-scrim--dialog"><section class="t3-dialog wpk" role="dialog" aria-modal="true" aria-label="Khu vực hành chính">
    <header class="wpk-head"><h2>Khu vực hành chính</h2><button type="button" class="wpc-x" aria-label="Đóng">${icon('close')}</button></header>
    <div class="wpk-top">
      <label class="wpk-search">${icon('search')}<input type="search" value="${esc(p.query || '')}" placeholder="${esc(hint)}" aria-label="${esc(hint)}">${clear}</label>
      <div class="wpk-steps" role="tablist">${step(1, 'Tỉnh / thành phố', p.province, { active: p.tab === 0, done: !!p.province })}${icon('chevronRight')}${step(2, 'Xã / phường', p.ward, { active: p.tab === 1, done: !!p.ward, enabled: !!p.province })}</div>
    </div>
    ${list}
  </section></div>`;
}

// ---------------------------------------------------------------- "Rời khỏi màn hình?" (web) — mẫu cảnh báo canh trái (detail-web.js)
export const leaveDialogWeb = () => alertDialogWeb({
  ic: 'alert', tone: 'warning', title: 'Rời khỏi màn hình?',
  desc: '<p>Những thay đổi chưa lưu sẽ bị mất.</p>',
  actions: `${button('Ở lại chỉnh sửa', { variant: 'secondary' })}${button('Rời khỏi', { tone: 'danger' })}`,
});
```

`styles/form-web.css:1-157`

```css
/* PT-05 web ≥ 1024 "Form + cột tóm tắt" (app/form-web.js). Chỉ token c45-v2; tiền tố wfm-. */
.wfm { background: #F6F8F9 /*surface-canvas*/; color: #0E1116 /*text-primary*/; font-size: 14px; line-height: 22px; font-weight: 500; }
.wfm button { font-family: inherit; }
.wfm .icon { width: 1em; height: 1em; flex: 0 0 auto; }
.wfm :focus-visible { outline: 2px solid #2F7A3A /*focus-ring*/; outline-offset: 2px; }
.wfm-scroll { flex: 1; min-height: 0; overflow: auto; padding: 24px /*space-6*/ 32px /*space-8*/ 32px /*space-8*/; }
.wfm-cols { display: grid; grid-template-columns: minmax(0, 1fr) 300px; gap: 24px /*space-6*/; max-width: 1100px; margin: 0 auto; align-items: start; }
.wfm-stack { display: flex; flex-direction: column; gap: 16px /*space-4*/; }

.wfm-card { padding: 20px 24px 24px; border: 1px solid #D0D5DA /*border-strong*/; border-radius: 12px /*radius-card*/; background: #FFFFFF /*surface-default*/; }
.wfm-card--lock { padding-bottom: 20px; }
.wfm-card--lock .wfm-card__head { margin-bottom: 0; }
.wfm-card__head { display: flex; align-items: center; gap: 12px; margin-bottom: 16px; }
.wfm-card__head h2 { flex: 1; display: flex; align-items: center; gap: 10px; margin: 0; font-size: 16px; line-height: 24px; font-weight: 700; letter-spacing: -0.1px; }
.wfm-n { display: grid; place-items: center; width: 24px; height: 24px; flex: 0 0 auto; border-radius: 50%; background: #E5E8EB /*surface-subtle*/; color: #4A535E /*text-secondary*/; font-size: 12px; font-weight: 700; }
.wfm-desc { margin: -8px 0 16px; font-size: 13px; color: #4A535E /*text-secondary*/; }
.wfm-opt, .wfm-req, .wfm-locktag { display: inline-flex; align-items: center; gap: 4px; padding: 0 8px; border-radius: 999px /*radius-pill*/; font-size: 12px; line-height: 22px; font-weight: 600; white-space: nowrap; }
.wfm-opt { background: #E5E8EB /*surface-subtle*/; color: #4A535E /*text-secondary*/; }
.wfm-req { background: #F8ECEC /*surface-danger*/; color: #B53232 /*text-danger*/; }
.wfm-locktag { padding: 0; color: #4A535E /*text-secondary*/; font-size: 14px; }
.wfm-locktag .icon { font-size: 16px; }
.wfm-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 16px 20px; }
.wfm-wide { grid-column: 1 / -1; }
.wfm .t3-label { margin-bottom: 6px; font-size: 13px; }
.wfm-sub { margin-top: 16px; }
.wfm-warn { margin-bottom: 16px; }
.wfm-err { margin: 8px 0 0; }

.wfm-side { position: sticky; top: 0; }
.wfm-sum { padding: 20px; border: 1px solid #D0D5DA /*border-strong*/; border-radius: 12px /*radius-card*/; background: #FFFFFF /*surface-default*/; }
.wfm-sum__who { display: flex; align-items: center; gap: 12px; padding-bottom: 16px; margin-bottom: 16px; border-bottom: 1px solid #E5E8EB /*border-default*/; }
.wfm-sum__who > div { display: flex; flex-direction: column; min-width: 0; }
.wfm-sum__who b { overflow: hidden; text-overflow: ellipsis; white-space: nowrap; font-size: 15px; font-weight: 700; }
.wfm-sum__who small { font-size: 12px; line-height: 18px; color: #4A535E /*text-secondary*/; }
.wfm-av { display: grid; place-items: center; width: 44px; height: 44px; flex: 0 0 auto; border-radius: 50%; background: #EBF4EE /*surface-success*/; color: #26612F /*text-brand*/; font-size: 20px; }
.wfm-sum h3 { margin: 0 0 8px; font-size: 12px; line-height: 18px; font-weight: 600; color: #4A535E /*text-secondary*/; }
.wfm-check { list-style: none; margin: 0 0 20px; padding: 0; display: flex; flex-direction: column; gap: 8px; font-size: 13px; }
.wfm-check li { display: flex; align-items: center; gap: 8px; }
.wfm-check i { display: grid; place-items: center; width: 16px; height: 16px; flex: 0 0 auto; border: 1.5px solid #868E98 /*border-input*/; border-radius: 50%; box-sizing: border-box; font-size: 10px; }
.wfm-check li.is-ok { color: #4A535E /*text-secondary*/; }
.wfm-check li.is-ok i { border-color: #2F7A3A /*action-primary-default*/; background: #2F7A3A /*action-primary-default*/; color: #FFFFFF /*text-inverse*/; }
.wfm-sum__note { margin: -8px 0 16px; font-size: 12px; color: #4A535E /*text-secondary*/; }
.wfm-sum__acts { display: flex; flex-direction: column; gap: 8px; }

/* ---------- PT-04 Trùng hồ sơ (hộp thoại web, duplicateDialogWeb) */
.wdp { max-width: 600px; overflow: auto; color: #0E1116 /*text-primary*/; font-size: 14px; line-height: 22px; font-weight: 500; }
.wdp button { font-family: inherit; }
.wdp .icon { width: 1em; height: 1em; flex: 0 0 auto; }
.wdp :focus-visible { outline: 2px solid #2F7A3A /*focus-ring*/; outline-offset: 2px; }
.wdp-head { display: flex; align-items: flex-start; gap: 16px; padding: 24px 12px 20px 24px; }
.wdp-head > div { flex: 1; min-width: 0; }
.wdp-head h2 { margin: 0; font-size: 18px; line-height: 26px; font-weight: 700; letter-spacing: -0.2px; }
.wdp-head p { margin: 4px 0 0; color: #4A535E /*text-secondary*/; }
.wdp-head .wpc-x { margin-top: -8px; }
.wdp-ic { display: grid; place-items: center; width: 40px; height: 40px; flex: 0 0 auto; border-radius: 50%; background: #F8ECEC /*surface-danger*/; color: #B53232 /*text-danger*/; font-size: 20px; }
.wdp-ic--warn { background: #F9F1E2 /*surface-warning*/; color: #935A0A /*text-warning*/; }
.wdp-mono { font-family: "JetBrains Mono",ui-monospace,SFMono-Regular,Menlo,monospace /*font-mono*/; font-size: 13px; }
.wdp-dash { color: #6B7480 /*text-muted*/; font-weight: 500; }
.wdp-cmp { display: grid; grid-template-columns: 1fr 1fr; gap: 12px; padding: 0 24px 24px; align-items: start; }
.wdp-cmp > section { padding: 14px 16px; border: 1px solid #D0D5DA /*border-strong*/; border-radius: 12px /*radius-card*/; }
.wdp-cmp__have { background: #F8FAFB /*neutral-50*/; display: flex; flex-direction: column; gap: 12px; }
.wdp-cmp h3 { margin: 0 0 10px; font-size: 12px; line-height: 18px; font-weight: 600; color: #4A535E /*text-secondary*/; }
.wdp-cmp__have h3 { margin-bottom: -2px; }
.wdp-cmp dl { margin: 0; display: flex; flex-direction: column; gap: 10px; }
.wdp-rec { display: flex; flex-direction: column; gap: 6px; }
.wdp-rec + .wdp-rec { padding-top: 12px; border-top: 1px solid #E5E8EB /*border-default*/; }
.wdp-rec > b { display: flex; align-items: center; gap: 8px; font-weight: 700; }
.wdp-rec > b .icon { color: #2F7A3A /*action-primary-default*/; }
.wdp-kv dt { font-size: 12px; line-height: 18px; color: #4A535E /*text-secondary*/; }
.wdp-kv dd { display: flex; align-items: center; flex-wrap: wrap; gap: 8px; margin: 0; font-weight: 600; overflow-wrap: anywhere; }
.wdp-kv.is-hit dd { color: #B53232 /*text-danger*/; }
.wdp-kv em { display: inline-flex; align-items: center; gap: 4px; padding: 0 6px; border-radius: 999px /*radius-pill*/; background: #F8ECEC /*surface-danger*/; font-style: normal; font-size: 11px; line-height: 18px; }
.wdp-foot { display: flex; justify-content: flex-end; gap: 8px; padding: 12px 24px; border-top: 1px solid #E5E8EB /*border-default*/; }
.wdp-foot .t3-btn { height: 40px; }

/* ---------- PT-06 Khu vực hành chính (hộp thoại web, pickerDialogWeb) */
.wpk { max-width: 640px; height: 600px; overflow: hidden; color: #0E1116 /*text-primary*/; font-size: 14px; line-height: 22px; font-weight: 500; }
.wpk button { font-family: inherit; }
.wpk .icon { width: 1em; height: 1em; flex: 0 0 auto; }
.wpk :focus-visible { outline: 2px solid #2F7A3A /*focus-ring*/; outline-offset: 2px; }
.wpk ul { list-style: none; margin: 0; padding: 0; }
.wpk-head { flex: 0 0 auto; display: flex; align-items: center; padding: 16px 12px 12px 24px; }
.wpk-head h2 { flex: 1; margin: 0; font-size: 18px; line-height: 26px; font-weight: 700; letter-spacing: -0.2px; }
.wpk-top { flex: 0 0 auto; display: flex; flex-direction: column; gap: 12px; padding: 0 24px 12px; border-bottom: 1px solid #E5E8EB /*border-default*/; }
.wpk-search { display: flex; align-items: center; gap: 8px; height: 40px; padding: 0 8px 0 12px; border: 1px solid #868E98 /*border-input*/; border-radius: 8px /*radius-input*/; background: #FFFFFF /*surface-default*/; color: #4A535E /*text-secondary*/; font-size: 18px; }
.wpk-search:focus-within { border-color: #2F7A3A /*action-primary-default*/; box-shadow: 0 0 0 3px #EBF4EE /*surface-success*/; }
.wpk-search input { flex: 1; min-width: 0; padding: 0; border: 0; outline: 0; background: transparent; font: inherit; font-size: 14px; color: #0E1116 /*text-primary*/; caret-color: #2F7A3A /*action-primary-default*/; }
.wpk-search input::placeholder { color: #6B7480 /*text-muted*/; opacity: 1; }
.wpk-search input::-webkit-search-cancel-button { display: none; }
.wpk-clear { display: grid; place-items: center; width: 28px; height: 28px; padding: 0; border: 0; border-radius: 50%; background: transparent; color: #4A535E /*text-secondary*/; font-size: 16px; cursor: pointer; }
.wpk-clear:hover { background: #E5E8EB /*surface-subtle*/; }
.wpk-steps { display: flex; align-items: center; gap: 6px; color: #6B7480 /*text-muted*/; font-size: 16px; }
.wpk-steps button { display: inline-flex; align-items: center; gap: 8px; min-height: 32px; padding: 4px 12px 4px 4px; border: 0; border-radius: 999px /*radius-pill*/; background: transparent; color: #4A535E /*text-secondary*/; font-size: 13px; line-height: 18px; text-align: left; cursor: pointer; }
.wpk-steps button b { font-weight: 600; }
.wpk-steps button small { font-size: 12px; color: #0E1116 /*text-primary*/; font-weight: 600; }
.wpk-steps button small::before { content: '·'; margin: 0 6px 0 0; color: #6B7480 /*text-muted*/; }
.wpk-steps button > span { display: grid; place-items: center; width: 22px; height: 22px; flex: 0 0 auto; border-radius: 50%; background: #E5E8EB /*surface-subtle*/; font-size: 12px; font-weight: 700; }
.wpk-steps button[aria-selected="true"] { background: #EBF4EE /*surface-brand*/; color: #26612F /*text-brand*/; }
.wpk-steps button[aria-selected="true"] > span, .wpk-steps button.is-done > span { background: #2F7A3A /*action-primary-default*/; color: #FFFFFF /*text-inverse*/; }
.wpk-steps button:disabled { opacity: 0.4 /*opacity-disabled*/; cursor: default; }
.wpk-grid { flex: 1; min-height: 0; overflow: auto; display: grid; grid-template-columns: 1fr 1fr; gap: 4px 8px; align-content: start; padding: 12px 16px 16px !important; }
.wpk-cell { position: relative; display: flex; flex-direction: column; width: 100%; min-height: 44px; padding: 8px 36px 8px 12px; border: 1px solid transparent; border-radius: 8px /*radius-button*/; background: transparent; color: inherit; text-align: left; cursor: pointer; }
.wpk-cell span { font-weight: 600; }
.wpk-cell small { font-size: 12px; line-height: 18px; color: #4A535E /*text-secondary*/; }
.wpk-cell:hover { background: #F8FAFB /*neutral-50*/; }
.wpk-cell.is-selected { background: #EBF4EE /*surface-brand*/; border-color: #BDD9C2 /*border-brand*/; color: #26612F /*text-brand*/; }
.wpk-cell i { position: absolute; top: 50%; right: 12px; transform: translateY(-50%); color: #2F7A3A /*action-primary-default*/; font-size: 18px; }
.wpk-empty { flex: 1; display: flex; flex-direction: column; align-items: center; justify-content: center; gap: 6px; padding: 24px; text-align: center; color: #4A535E /*text-secondary*/; }
.wpk-empty > .icon { margin-bottom: 4px; color: #6B7480 /*text-muted*/; font-size: 32px; }
.wpk-empty b { color: #0E1116 /*text-primary*/; font-weight: 600; }
.wpk-empty span { font-size: 13px; }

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


Đầu trang có đường dẫn (dùng chung 10-8m…o) và hộp cảnh báo canh trái:

`styles/detail-web.css:160-166`

```css
.wcn-head { flex: 0 0 auto; padding: 12px 32px 16px; background: #FFFFFF /*surface-default*/; border-bottom: 1px solid #E5E8EB /*border-default*/; }
.wcn-crumb button { display: inline-flex; align-items: center; gap: 2px; margin: 0 0 8px -6px; padding: 2px 6px; border: 0; border-radius: 6px; background: transparent; color: #26612F /*text-brand*/; font-size: 13px; font-weight: 600; cursor: pointer; }
.wcn-crumb button:hover { background: #EBF4EE /*surface-success*/; }
.wcn-head__row { display: flex; align-items: flex-end; justify-content: space-between; gap: 16px; }
.wcn-head h1 { margin: 0; font-size: 22px; line-height: 32px; font-weight: 700; letter-spacing: -0.3px; }
.wcn-head p { margin: 0; font-size: 13px; color: #4A535E /*text-secondary*/; }
.wcn-head p b { color: #0E1116 /*text-primary*/; font-weight: 600; }
```

`app/detail-web.js:164-170`

```js
// ---------------------------------------------------------------- Hộp cảnh báo canh trái (chọn qua /impeccable live, 2026-11-27)
// Biểu tượng tròn theo tone bên trái + tiêu đề + câu mô tả, một nút Đóng, nút canh phải. Dùng cho "Kích hoạt lại KH & NCC?".
export function alertDialogWeb({ ic, tone, title, desc, actions }) {
  return `<div class="sh-scrim sh-scrim--dialog"><section class="t3-dialog wrc" role="alertdialog" aria-modal="true" aria-label="${esc(title)}">
    <div class="wrc-top"><span class="wrc-ic wrc-ic--${tone}">${icon(ic)}</span><div><h2>${esc(title)}</h2>${desc}</div><button type="button" class="wpc-x" aria-label="Đóng">${icon('close')}</button></div>
    <footer class="wdc-foot">${actions}</footer></section></div>`;
}
```

`styles/detail-web.css:113-116`

```css
.wdc-foot { display: flex; justify-content: flex-end; gap: 8px; padding: 12px 24px; border-top: 1px solid #E5E8EB /*border-default*/; }
.wdc-foot .t3-btn { height: 40px; }
.wdc-foot .t3-btn--primary.t3-btn--warning { background: #935A0A /*warning-500*/; }
.wdc-foot .t3-btn--primary.t3-btn--warning:hover { background: #70450C /*warning-800*/; }
```

`styles/detail-web.css:232-248`

```css
.wrc { max-width: 440px; overflow: hidden; color: #0E1116 /*text-primary*/; font-size: 14px; line-height: 22px; font-weight: 500; }
.wrc button { font-family: inherit; }
.wrc .icon { width: 1em; height: 1em; flex: 0 0 auto; }
.wrc :focus-visible { outline: 2px solid #2F7A3A /*focus-ring*/; outline-offset: 2px; }
.wrc-top { display: flex; align-items: flex-start; gap: 14px; padding: 22px 12px 20px 24px; }
.wrc-top > div { flex: 1; min-width: 0; }
.wrc-top h2 { margin: 0; font-size: 18px; line-height: 26px; font-weight: 700; letter-spacing: -0.2px; }
.wrc-top p { margin: 4px 0 0; color: #4A535E /*text-secondary*/; }
.wrc-top .wpc-x { margin-top: -6px; }
.wrc-ic { display: grid; place-items: center; width: 40px; height: 40px; flex: 0 0 auto; border-radius: 50%; font-size: 20px; }
.wrc-ic--success { background: #EBF4EE /*surface-success*/; color: #2F7A3A /*text-success*/; }
.wrc-ic--warning { background: #F9F1E2 /*surface-warning*/; color: #935A0A /*text-warning*/; }
.wrc-ic--danger { background: #F8ECEC /*surface-danger*/; color: #B53232 /*text-danger*/; }
.wrc .wdc-foot .t3-btn { height: 40px; }
.wrc-top p + p { margin-top: 6px; }
.wrc .wdc-foot .t3-btn--primary.t3-btn--warning { background: #935A0A /*warning-500*/; }
.wrc .wdc-foot .t3-btn--primary.t3-btn--warning:hover { background: #70450C /*warning-800*/; }
```


### Ánh xạ phần tử → Flutter

| Prototype | Flutter |
|---|---|
| `.mfm-bar` (‹ 44 + tiêu đề + "Loại hồ sơ: …") | `PartnerNarrowBar(title, subtitle, onBack)` (10-8n, 10-8o dùng lại): nền `surface` gạch dưới, nút `VIcons.chevronLeft` 44 |
| `.mfm-grp` / `.mfm-gh` / `.mfm-card` | `PartnerFormGroup(title, tag, child)`: tiêu đề `bodyDefault` w700 + `PartnerFormTag` ("Bắt buộc" `surfaceBrand`/`textBrand`, "Tùy chọn" `VColors.neutral150`/`textSecondary`); thẻ `surface` viền `borderStrong` bo `card` đệm 16, khe ô 16 |
| `.mfm-more` | `PartnerFormCollapsedRow(title, onTap)`: dòng 56 tiêu đề + "Tùy chọn" + `chevronDown` |
| `.mfm-foot`, `.mfm-need` | `PartnerFormFooter(need, primaryLabel, secondaryLabel, onPrimary, onSecondary, busy)` (10-8o dùng lại; `onPrimary` null = nút chính tắt): `SafeArea(top: false)`, gạch trên, dòng ⓘ `bodySmall` `textSecondary` |
| `.wcn-head` + `.wcn-crumb` | `PartnerWebCrumbHeader(crumb, onCrumb, current, title, subtitle, trailing)` (10-8n, 10-8o dùng lại); `current` != null → "‹ crumb  /  **current**" (`wd-crumb`, 10-8n) |
| `.wfm-cols` / `.wfm-stack` / `.wfm-side` | `PartnerFormWideLayout(main, side)`: tối đa 1100 giữa (`max-width: 1100px`), khe cột 24, khe thẻ 16, đệm 24 / 32, cột phải 300 dính (`CustomScrollView` + `SliverToBoxAdapter`; cột phải `Align(topCenter)` trong `Stack` với `Positioned` bám đỉnh khung nhìn) |
| `.wfm-card` / `.wfm-card__head` / `.wfm-n` | `PartnerWideCard(number, title, tag, description, child)`: đệm 20 / 24 / 24, viền `borderStrong` bo `card`; số tròn 24 nền `surfaceSubtle` chữ 12 w700 `textSecondary`; tiêu đề 16 w700; nhãn viên 22: `.wfm-req` "Bắt buộc" `dangerBg` / `textDanger`, `.wfm-opt` "Tùy chọn" `surfaceSubtle` / `textSecondary` (Q4) |
| `.wfm-grid` / `.wfm-wide` | `PartnerFieldGrid(children, wide: Set<int>)`: hai cột khe 16 (dọc) / 20 (ngang); phần tử `wide` chiếm cả hàng; dưới 640 bề ngang thẻ → một cột (Q15, không có trong prototype) |
| `.wfm-sum`, `.wfm-check` | `PartnerSaveSummary(icon, name, caption, checks, note, primary, secondary)` (10-8o dùng lại cho PT-09, PT-11) |
| `.wfm-card--lock`, `.wfm-locktag` | `PartnerWideCard` dạng một dòng + viên `VColors.neutral150` có `VIcons.lock` |
| `.t3-unit` | `PartnerUnitField(label, value, hint, icon, enabled, onTap, onClear)` (thay `_AdministrativeUnitTouchField`) |
| `.t3-note` + `.t3-note__count` | `VTextArea(minLines: 4, maxLength: 500)` + bộ đếm `caption` góc phải dưới |
| `.wdp-*` | `PartnerDuplicateDialog` (web) |
| `.wpk-*` / `.mpk-*` | `PartnerUnitPickerDialog` (web) / `PartnerUnitPickerSheet` (iPhone) — cùng `PartnerUnitPickerController` (tab, tỉnh, xã, từ khoá) |
| `.wrc-*` + `.wdc-foot` | `PartnerAlertDialog({icon, tone, title, List<String> lines, List<Widget> actions, Widget? extra})` (10-8n, 10-8o dùng lại): hộp 440, ô icon tròn 40 nền theo tone, nút Đóng 40, chân gạch trên nút cao 40 canh phải; nút cảnh báo `warning`-500 (`VColors.yellow500`) |

## Bảng "Đang làm gì"

| Thứ bị thay | Đang làm gì | Sau khi sửa | Test giữ hành vi |
|---|---|---|---|
| Mục đóng / mở + "Bỏ qua \| Tiếp" | Kiểm từng mục khi "Tiếp", ✓ mục xong | Bỏ (**đổi có chủ đích**) | `partner_create_cubit_test` ca `continue/skip…` xoá; `partner_create_form_test` viết lại |
| Lưu | Kiểm toàn bộ → mở mục lỗi đầu | Kiểm toàn bộ → cuộn tới ô lỗi đầu (Q2) | Task 2 |
| | Trùng → sheet; "Tiếp tục tạo mới" gửi `confirmDuplicate` | Nguyên; web hộp so sánh | có sẵn `partner_create_form_test` ca `wgt_e01_u02_fr06_01`, `fr06_02` (**giữ** khi viết lại file ở Task 3) |
| Trùng ở màn người liên hệ | `partner_contact_form_page.dart:63` gọi `showPartnerDuplicateSheet` | Nguyên (chữ ký cũ giữ, `onOpen` từng thẻ là tham số tuỳ chọn) | có sẵn `partner_contacts_page_e2e_test` |
| | Tạo xong `onCreated(id)`; sửa xong pop + toast ở hồ sơ | Nguyên | có sẵn `partner_create_page_test`, `partner_update_e2e_test` |
| Rời màn | Đã nhập → hỏi; chưa nhập → đi luôn | Nguyên; web hộp cảnh báo | có sẵn `partner_create_page_test` |
| Khu vực | Chọn tỉnh → tab xã; đổi tỉnh xoá xã; tìm bỏ dấu | Nguyên; thứ tự Việt (**đổi có chủ đích**) | có sẵn `partner_delivery_section_test`; T0 |
| Sửa | Tải chi tiết → điền; chưa đổi thì nút tắt | Nguyên | có sẵn `partner_update_e2e_test` |

## Review Focus

1. **Tổ chức (iPhone), đang cuộn ở đáy, lỗi chỉ ở "SĐT phụ" người liên hệ chính rồi bấm "Lưu & Xem":** cuộn lên đúng ô đó, bàn phím mở ở ô đó (`fieldOrder` có `primaryContactSecondaryPhone`). Test ở Task 3.
2. **Web 840 × 900 (không thanh bên):** cột phải 300 + thẻ vẫn đủ chỗ, lưới ô về một cột khi thẻ < 640 (Q15), không tràn. Test ở Task 3.
3. **Gõ dở rồi bấm "‹ KH & NCC" trên web:** hỏi "Rời khỏi màn hình?" đúng một lần. Test ở Task 3. Nút back trình duyệt: giới hạn đã biết (Q16), chỉ kiểm tay.
4. **Sửa tổ chức mở thẳng URL (không có `extra`):** tiêu đề lúc tải "Chỉnh sửa KH & NCC", tải xong "Chỉnh sửa tổ chức". Test ở Task 2 (mức trang).
5. **Trùng "có thể" với 2 hồ sơ:** chạm hồ sơ thứ hai mở đúng id thứ hai, form không bị pop hai lần. Test ở Task 4.
6. **Xoá file (Q14):** `presentation.dart` không còn export file đã xoá; `dart analyze lib test` sạch. Kiểm ở cuối Task 3.

---

### Task 0: Test giữ hành vi trên code cũ

**Files:**
- Modify: `apps/erp/test/features/partner/presentation/pages/partner_create_page_test.dart`, `test/features/partner/presentation_module/widgets/partner_delivery_section_test.dart`

- [x] **Step 1: Viết ca** (tìm theo chữ / `Key`, không theo bố cục):

```dart
testWidgets('T0: save disabled until role, name and phone', …)
testWidgets('T0: possible duplicate → Tiếp tục tạo mới sends confirmDuplicate', …)
testWidgets('T0: edit without change keeps save disabled', …)
testWidgets('T0: changing province clears ward', …)
testWidgets('T0: leaving with changes asks, without changes pops', …)
```

- [x] **Step 2: Chạy, phải xanh trên code cũ** — `cd apps/erp && flutter test test/features/partner/presentation/pages/partner_create_page_test.dart test/features/partner/presentation_module/widgets/partner_delivery_section_test.dart`

### Task 1: Prototype (Q7, Q10, Q11) + ảnh

**Files:**
- Modify: `specs/themes/theme-03/03.design/prototype/html/app/{form.js,form-web.js,form-mobile.js,data.js,cases.js}`, `styles/{form-web.css,t3.css}`, `README.md`, `tests/*.test.mjs`

- [x] **Step 1:** `formTitle({edit, type, loading})` bỏ ép `person` khi đang tải (Q7); banner hoá đơn ở `form-web.js:50`, `form-mobile.js:45` chỉ hiện khi `invoiceWarning(s) && (s.taxCode || s.invoiceName || s.invoiceAddress || s.submitted)` (Q9; thêm `submitted: false` vào `EMPTY`, ca muốn thấy banner khi trống đặt `submitted: true`); `filterProvinces` sắp theo `foldVietnamese(a).localeCompare(foldVietnamese(b))`, bằng nhau so chuỗi gốc (Q11); thẻ khớp (`duplicateSheet`) và khối `wdp-rec` thêm `chevronRight` 20 bên phải, `role="button"` (Q10). Sửa câu mô tả ca `form__edit-loading`, `form__org-*`, `duplicate__*`, `picker__*`; README điểm 22, 27, 30, 31, 32: "sửa ở 10-8m".
- [x] **Step 2:** `node --test` PASS; `node tools/capture.mjs form__edit-loading`, `form__org-new`, `form__org-contact`, `form__org-invoice`, `form__org-invoice-partial`, `duplicate`, `picker`; chép lại `proto-*` vào `docs/refactor/plans/P10/img/10-8m/`.

### Task 2: Cubit + validator + cuộn tới lỗi

**Files:**
- Modify: `apps/erp/lib/features/partner/logic/{partner_create_cubit,partner_create_state,partner_create_form_validator}.dart`, `apps/erp/lib/core/router/app_router.dart:221-240` (đọc `extra`), `apps/erp/lib/features/partner/presentation/pages/partner_create_page.dart` (tham số `partnerType`, tiêu đề lúc tải, `VLoading`), `apps/erp/lib/features/partner/presentation/pages/partner_detail_page.dart:89` (truyền `extra`)
- Test: Modify `test/features/partner/logic/partner_create_cubit_test.dart`, Modify `test/features/partner/logic/partner_create_form_validator_test.dart` (đã có ca MST — giữ), Modify `test/features/partner/presentation/pages/partner_create_page_test.dart` (ca tiêu đề)

**Interfaces:**
- Produces:

```dart
// PartnerCreateFormValidator
// Thứ tự = thứ tự ô trên màn (form-web.js BODY, lưới xếp theo hàng; iPhone cùng thứ tự):
// cá nhân: Họ và tên, SĐT chính, SĐT phụ, Email; tổ chức: Tên tổ chức, SĐT chính, Email;
// người liên hệ chính: Họ và tên, SĐT chính, SĐT phụ, Email; hoá đơn: MST, Email nhận HĐ.
// Phải chứa MỌI khoá validateAll sinh ra (test kiểm).
static const List<String> fieldOrder = ['roles', 'fullName', 'organizationName', 'phone', 'secondaryPhone', 'email',
  'primaryContactName', 'primaryContactPhone', 'primaryContactSecondaryPhone', 'primaryContactEmail', 'taxCode', 'invoiceEmail'];
static String? firstErrorField(Map<String, String> errors);
// PartnerCreateState: bỏ activeSection, completedSections; thêm bool get showInvoiceWarning (Q9: có nhập 1 trong 3 ô HĐ || submitAttempted); bool submitAttempted
// PartnerCreateCubit: KHÔNG thêm tham số (Q7)
// PartnerCreatePage.edit({..., PartnerType? partnerType}) — chỉ để tiêu đề lúc tải; null → 'Chỉnh sửa KH & NCC'
```

- [x] **Step 1: Viết test**

```dart
test('firstErrorField follows form order', …)                  // {'email':…, 'phone':…} → 'phone'
test('fieldOrder covers every key validateAll can emit', …)     // tổ chức + người liên hệ chính, mọi ô sai → mọi khoá ∈ fieldOrder
test('submit with errors sets errors and submitAttempted, no section state', …)
test('invoice warning hidden until an invoice field or submit', …)   // tổ chức mới: false; taxCode '0312345678' → true; submit → true
// partner_create_page_test.dart
testWidgets('edit title while loading follows partnerType, falls back to KH & NCC', …)
// partnerType: organization → 'Chỉnh sửa tổ chức' trước khi tải xong; null → 'Chỉnh sửa KH & NCC'; tải xong tổ chức → 'Chỉnh sửa tổ chức'
```

- [x] **Step 2: Chạy → FAIL** — `flutter test test/features/partner/logic/partner_create_cubit_test.dart test/features/partner/logic/partner_create_form_validator_test.dart test/features/partner/presentation/pages/partner_create_page_test.dart`
- [x] **Step 3: Cài đặt** Q1, Q7, Q9. Router `partner.edit`: `partnerType: state.extra is PartnerType ? state.extra as PartnerType : null`; `partner_detail_page.dart:89`: `context.push<bool>('/partner/$partnerId/edit', extra: <PartnerType của hồ sơ đang xem>)`. Grep lại `'/edit'` trong `lib/features/partner` để chắc không còn chỗ mở màn sửa khác.
- [x] **Step 4: Chạy → PASS** (lệnh Step 2)

### Task 3: Trang form hai khung (PT-05) + rời màn

**Files:**
- Create: `apps/erp/lib/features/partner/presentation/shared/{partner_narrow_bar,partner_web_crumb_header,partner_alert_dialog,partner_form_layout}.dart`; `presentation/widgets/form/{partner_form_narrow,partner_form_wide,partner_form_fields,partner_unit_field,partner_form_footer,partner_save_summary}.dart`
- Modify: `pages/partner_create_page.dart`, `widgets/{partner_create_form,partner_role_section,partner_person_section,partner_organization_section,partner_primary_contact_section,partner_invoice_section,partner_delivery_section,partner_note_section,partner_leave_form_dialog}.dart` (gom vào `partner_form_fields.dart` các ô theo mục; xoá file mục cũ khi hết người dùng)
- Delete (Q14, **Step 5**, sau khi form mới chạy): `widgets/{partner_form_field_row,partner_ward_search_dropdown,partner_compact_field,partner_section_shell,partner_form_section}.dart`; Modify `lib/features/partner/presentation.dart` (xoá `export 'presentation/widgets/partner_ward_search_dropdown.dart';`)
- Test: `test/features/partner/presentation_module/widgets/partner_create_form_test.dart`, `test/features/partner/presentation/pages/partner_create_page_test.dart`, Create `test/features/partner/presentation/shared/partner_form_shared_test.dart`
- Viết lại `partner_create_form_test.dart`: **bỏ** các ca đóng / mở mục và "Bỏ qua | Tiếp" ('section header toggles expand and collapse', 'next action is compact and wider', 'note section has no skip/next actions', 'collapsing section preserves entered field values', `wgt_e01_u02_fr02_01` phần "accordion" → đổi thành "một trang"); **giữ** (sửa cách tìm nếu cần, giữ ý): 'role buttons toggle independently…', 'titles are free-text fields', 'person phone fields reject invalid characters…', ca dòng 257, 'tax code keeps digits only…', `wgt_e01_u02_fr04_01`, `wgt_e01_u02_fr05_01`, ca dòng 383, `wgt_e01_u02_fr06_01`, `wgt_e01_u02_fr06_02`, 'submitting disables and loads the primary action', 'permission denial removes save action…'

**Interfaces:**
- Consumes: Task 2; 10-8l `showPartnerDialog`, `PartnerDialogCloseButton`.
- Produces (10-8n, 10-8o dùng):

```dart
class PartnerNarrowBar extends StatelessWidget implements PreferredSizeWidget { const PartnerNarrowBar({super.key, required String title, String? subtitle, VoidCallback? onBack, List<Widget> actions = const []}); }
class PartnerWebCrumbHeader extends StatelessWidget { const PartnerWebCrumbHeader({super.key, required String crumb, required VoidCallback onCrumb, String? current, required Widget title, Widget? subtitle, Widget? trailing, Widget? leading}); }
// title là Widget để 10-8n đặt hàng avatar + tên; 10-8m / 10-8o truyền Text 22 w700. leading: avatar 56 (10-8n)
Future<T?> showPartnerAlertDialog<T>({required BuildContext context, required VIcons icon, required PartnerTone tone, required String title, required List<String> lines, Widget? extra, required List<Widget> Function(BuildContext dialogContext) actions});
enum PartnerTone { success, warning, danger }
class PartnerFormGroup extends StatelessWidget { const PartnerFormGroup({super.key, required String title, PartnerFormTagKind? tag, required Widget child}); }
enum PartnerFormTagKind { required, optional }
class PartnerFormFooter extends StatelessWidget { const PartnerFormFooter({super.key, String? need, required String primaryLabel, required String secondaryLabel, required VoidCallback? onPrimary, required VoidCallback? onSecondary, bool busy = false}); }
class PartnerFormWideLayout extends StatelessWidget { const PartnerFormWideLayout({super.key, required List<Widget> main, required Widget side, ScrollController? controller}); }
class PartnerFieldGrid extends StatelessWidget { const PartnerFieldGrid({super.key, required List<Widget> children, Set<int> wide = const {}}); }
class PartnerSaveCheck { const PartnerSaveCheck(this.label, this.ok); }
class PartnerSaveSummary extends StatelessWidget {
  const PartnerSaveSummary({super.key, Widget? who, String title = 'Cần có để lưu', required List<PartnerSaveCheck> checks, String? note, required Widget primary, Widget? secondary});
}
```

- [x] **Step 1: Viết test**

```dart
testWidgets('390: one scroll page, no Bỏ qua / Tiếp, section titles without numbers', …)
testWidgets('390: delivery and note collapsed when empty, tap expands', …)
testWidgets('390: footer lists only missing items, respects bottom safe area', …) // 'Cần có để lưu: vai trò, họ và tên, SĐT chính'; viewPadding.bottom 34 → nút cách đáy ≥ 34
testWidgets('390: edit unchanged shows Chưa có thay đổi để lưu.', …)
testWidgets('save with errors scrolls to the first error field and focuses it', …)
// tổ chức, bật người liên hệ chính, cuộn đáy, chỉ SĐT phụ người liên hệ sai → ô đó hiện trong khung nhìn và có focus (Review Focus 1)
testWidgets('1280: cards open, two-column grid, locked type card', …)
testWidgets('1280: summary checks turn green as fields fill', …)
testWidgets('1280: crumb asks to leave once when dirty', …)            // chạm "‹ KH & NCC" hai lần nhanh → một hộp (không test nút back trình duyệt, Q16)
testWidgets('1280: leave dialog Rời khỏi pops the page; Ở lại keeps', …)
testWidgets('840x900: grid falls back to one column, no overflow', …)
testWidgets('org invoice warning appears after typing tax code', …)
testWidgets('320 at text scale 2.0 does not overflow', …)
```

- [x] **Step 2: Chạy → FAIL** — `flutter test test/features/partner/presentation_module/widgets/partner_create_form_test.dart test/features/partner/presentation/pages/partner_create_page_test.dart test/features/partner/presentation/shared`
- [x] **Step 3: Cài đặt** Q2–Q6, Q8, Q12, Q15, Q16.
- [x] **Step 4: Chạy → PASS** (lệnh Step 2) và `flutter test test/features/partner/presentation/pages/partner_update_e2e_test.dart test/features/partner/presentation/partner_4w_behavior_preservation_test.dart test/features/partner/presentation/pages/partner_list_page_test.dart` (hai file sau có dựng `PartnerCreatePage`)
- [x] **Step 5: Xoá file (Q14)** — grep từng tên lớp / tên file (`PartnerFormFieldRow`, `PartnerWardSearchDropdown`, `PartnerCompact`, `PartnerSectionShell`, `PartnerFormSection`) trong `lib test`, chỉ còn chính file đó mới xoá; xoá dòng export trong `presentation.dart`. Chạy `dart analyze lib test` + lệnh Step 4.

### Task 4: Trùng hồ sơ (PT-04) + chọn khu vực (PT-06)

**Files:**
- Create: `widgets/form/{partner_duplicate_dialog,partner_unit_picker_sheet,partner_unit_picker_dialog,partner_unit_picker_controller}.dart`
- Modify: `widgets/partner_duplicate_sheet.dart` (thẻ khớp bấm được; **giữ chữ ký `showPartnerDuplicateSheet`**, thêm `ValueChanged<String>? onOpen` tuỳ chọn — `partner_contact_form_page.dart:63` (10-8o) vẫn gọi kiểu cũ; `onOpen == null` → thẻ không bấm được, không có `›`), `widgets/partner_create_form.dart` (`_showDuplicate` → `showPartnerDuplicate`)
- Delete: `widgets/partner_administrative_unit_picker_sheet.dart` (thay bằng hai file mới; dữ liệu `presentation/data/vn_administrative_units_loader.dart` giữ)
- Test: Create `test/features/partner/presentation_module/widgets/partner_duplicate_test.dart` (ca trùng mới), `partner_delivery_section_test.dart`, Create `partner_unit_picker_test.dart`; chạy lại `partner_create_form_test.dart` (ca `fr06_01`, `fr06_02`) và `test/features/partner/presentation/pages/partner_contacts_page_e2e_test.dart` (màn người liên hệ dùng sheet trùng). **Không** dùng `partner_flows_error_test.dart` (file đó là H14–H16 người liên hệ / xoá mềm)

**Interfaces:**
- Produces:

```dart
Future<void> showPartnerDuplicate({required BuildContext context, required PartnerDuplicateMatchLevel level, required List<PartnerDuplicateMatchDto> matches,
  required PartnerDuplicateInput mine, required VoidCallback onBack, required ValueChanged<String> onOpen, VoidCallback? onContinue});
class PartnerDuplicateInput { const PartnerDuplicateInput({required this.isPerson, required this.name, required this.phone, required this.email}); }
Future<VnUnitSelection?> showPartnerUnitPicker({required BuildContext context, required List<VnAdministrativeUnit> units, String? province, String? ward, int initialTab = 0});
class VnUnitSelection { const VnUnitSelection({required this.province, this.ward}); }
List<VnAdministrativeUnit> sortUnitsVietnamese(List<VnAdministrativeUnit> units); // Q11
```

- [x] **Step 1: Viết test**

```dart
test('provinces sort Vietnamese-aware', …)                                   // 'Thành phố Đà Nẵng' trước 'Thành phố Hà Nội'; 'Tỉnh Điện Biên' trước 'Tỉnh Gia Lai'
testWidgets('390: tabs, ward tab disabled until a province, selected row has check', …)
testWidgets('1280: picker dialog has exactly one close button and a two-column grid', …)
testWidgets('search folds accents and shows the empty message', …)          // 'sai gon' → 'Không tìm thấy tỉnh / thành phố'
testWidgets('390: tapping the second match opens its id', …)
testWidgets('1280: duplicate dialog marks the hit field and lists both records', …) // '(2)', 'Trùng'
testWidgets('1280: exact duplicate offers Quay lại and Đi đến hồ sơ only', …)
```

- [x] **Step 2: Chạy → FAIL** — `flutter test test/features/partner/presentation_module/widgets/partner_unit_picker_test.dart test/features/partner/presentation_module/widgets/partner_duplicate_test.dart test/features/partner/presentation_module/widgets/partner_delivery_section_test.dart`
- [x] **Step 3: Cài đặt** Q10, Q11.
- [x] **Step 4: Chạy → PASS** (lệnh Step 2) và `flutter test test/features/partner/presentation_module/widgets/partner_create_form_test.dart test/features/partner/presentation/pages/partner_contacts_page_e2e_test.dart`

### Task 5: Golden + đối chiếu ảnh

**Files:**
- Create: `apps/erp/test/features/partner/presentation/partner_form_golden_test.dart`

- [x] **Step 1: Golden** theo khuôn 10-8l Task 5, dữ liệu `form.js:270-287` (`EMPTY`, `PERSON`, `ORG`, `ORG_SAVED`), mọi ca ở mục Ảnh × 390 / 1280 → `img/10-8m/flutter-<ca>-<rộng>.png`. Ca có `scrollTo: 'end'` cuộn tới cuối trước khi chụp.
- [x] **Step 2: Chạy** — `flutter test test/features/partner/presentation/partner_form_golden_test.dart --update-goldens`
- [x] **Step 3: So từng cặp**, sửa lệch > 2 px; ghi lệch chấp nhận ở mục Kết quả.
- [x] **Step 4: Kiểm toàn phạm vi**

Run: `cd apps/erp && flutter test test/features/partner && dart analyze lib test && dart run tool/check_feature_imports.dart`
Expected: PASS; không info / warning mới ở `features/partner`; không vi phạm import mới.

## Kiểm tay (người dùng)

- [ ] iPhone: tạo cá nhân / tổ chức (thiếu, sai, trùng chắc chắn, có thể trùng → tạo tiếp / xem hồ sơ thứ hai), sửa (chưa đổi, đổi, xung đột), mở / thu gọn giao hàng + ghi chú, chọn tỉnh / xã, rời màn; nút không đè thanh home.
- [ ] Web 1280 và 900: Tab theo thứ tự ô, cột phải đứng yên khi cuộn, đường dẫn ‹, Esc đóng hộp, hộp khu vực một nút Đóng.
- [ ] Web: gõ dở rồi bấm back trình duyệt — ghi lại hành vi thực tế (Q16: không chặn được, chấp nhận).
- [ ] Màn người liên hệ (10-8o chưa làm): trùng SĐT vẫn hiện sheet trùng như cũ.
- [ ] CHECKLIST PT-04, PT-05, PT-06 cột "Mới".

## Kết quả

- Hoàn thành Task 0 → Task 5 (2026-11-28).
- `node --test`: 18/18 PASS; chụp lại `proto-*` cho các ca Q7, Q9, Q10, Q11.
- `flutter test test/features/partner`: 485/485 PASS (bao gồm 50 ảnh golden `flutter-<ca>-{390,1280}.png`).
- `dart analyze lib/features/partner test/features/partner`: 0 issues.
- `dart run tool/check_feature_imports.dart`: không có vi phạm import mới ở `features/partner`.
- Chờ người dùng kiểm tay trên iPhone & Web (mục Kiểm tay).
- Lệch ảnh chấp nhận (sau sửa review): golden không vẽ nền form phía sau hộp thoại / sheet (khung test chỉ có hộp); 390 không có thanh trạng thái 24 px như khung iPhone prototype; bóng hộp thoại thành dải đặc vì `debugDisableShadows` của flutter_test; dữ liệu hộp trùng khác prototype (fake repo); icon `VIcons` (Material / Lucide) lệch nét nhỏ so với Lucide prototype; `›` hộp trùng màu `textMuted` theo Q10 (prototype web xanh).

## Review

Review 2026-11-28 (Claude). Chạy lại: `flutter test test/features/partner` 485/485 xanh; `dart analyze lib test` không có info / warning ở `features/partner`; `check_feature_imports` không thêm vi phạm (các dòng partner R1/R2 có từ trước). Logic Task 2 (Q1, Q7, Q9: `fieldOrder`, `firstErrorField`, `submitAttempted`, `showInvoiceWarning`, `extra` an toàn ở router, `_openEdit` truyền `PartnerType`), cuộn + focus tới ô lỗi đầu (Review Focus 1), tiêu đề lúc tải (Review Focus 4), hỏi rời màn một lần (Review Focus 3), sắp xếp Việt (Q11), hộp khu vực một nút Đóng (Q11), thẻ trùng bấm được + `onOpen` tuỳ chọn ở `showPartnerDuplicateSheet` (Q10), bỏ export `partner_ward_search_dropdown` (Q14) khớp plan. Ảnh 390 khớp prototype. **Chưa đạt — cần sửa:**

| # | Mức | Lỗi | Sửa |
|---|---|---|---|
| R1 | Cao | Web ≥ 1164: cột tóm tắt lệch trái 32 px và **đè 8 px lên thẻ** (thấy ở `flutter-form__person-new-1280.png`: thẻ hết ở x≈866, cột phải bắt đầu x≈858; prototype khe 24, cột phải 890–1190). `PartnerFormWideLayout` tính `rightInset = (maxWidth − 1100) / 2 + space8`, nhưng `SingleChildScrollView` đã có đệm ngang `space8` nên khối 1100 canh giữa bắt đầu ở `(maxWidth − 1100) / 2`, không cộng thêm 32. Golden xanh vì ảnh chụp từ code lỗi (Task 5 Step 3 "so từng cặp" chưa bắt) | `rightInset = math.max(VSpacing.space8, (constraints.maxWidth − 1100) / 2)`. Thêm test 1280: `getRect(thẻ cuối).right + 24 <= getRect(PartnerSaveSummary).left` và cột phải kết thúc ở 1190. Chụp lại golden 1280 |
| R2 | Trung bình | ‹ đường dẫn / ← / "Hủy" không làm gì khi mở thẳng URL `/partner/new` hoặc `/partner/:id/edit` (web gõ URL, tải lại trang): hai route là `GoRoute` cấp trên cùng, không có trang dưới; `_requestLeave` chỉ `pop` khi `canPop()`, kể cả sau "Rời khỏi". Code cũ cũng vậy với nút ←, nhưng đường dẫn "‹ KH & NCC" mới ở web làm ca này dễ gặp | Không `canPop` → `context.go('/partner')` (tạo) / `context.go('/partner/$partnerId')` (sửa), cả khi chưa sửa lẫn sau "Rời khỏi". Thêm test: dựng router chỉ có route form, bấm ‹ → về `/partner` |
| R3 | Trung bình | 6 file mục cũ còn trong `lib` không ai dùng: `partner_role_section.dart`, `partner_person_section.dart`, `partner_organization_section.dart`, `partner_primary_contact_section.dart`, `partner_invoice_section.dart`, `partner_delivery_section.dart` (+ `partner_outlined_field.dart` chỉ 4 file trên dùng). Task 3 ghi "xoá file mục cũ khi hết người dùng". `partner_delivery_section_test.dart` (gồm "T0: changing province clears ward") đang test widget chết `PartnerDeliverySection`, không test `PartnerDeliveryFields` đang chạy | Chuyển các ca của `partner_delivery_section_test.dart` sang dựng `PartnerDeliveryFields` (hoặc cả form), rồi xoá 7 file. Grep lại `lib test`, chạy `dart analyze lib test` |
| R4 | Trung bình | Bỏ mất `dismissDuplicate()`: code cũ "Quay lại" gọi `cubit.dismissDuplicate()`; nay `_showDuplicate` truyền `onBack: () {}`, đóng bằng X / Esc / chạm nền cũng không gọi → trạng thái giữ `duplicate` + `duplicateMatches` sau khi đóng hộp | Sau `await showPartnerDuplicate(...)`: nếu cubit còn `status == duplicate` (đóng bằng Quay lại / X / Esc / nền) thì `cubit.dismissDuplicate()`. Thêm ca test: đóng hộp → `state.status == initial`, `duplicateMatches` rỗng |
| R5 | Thấp | Thẻ "1 Loại hồ sơ": Flutter vẽ viên `neutral150` chữ caption 12; prototype `.wfm-locktag` không nền, `padding: 0`, chữ 14 `textSecondary`, icon 16 (`form-web.css:20-21`) | Bỏ nền / đệm, chữ `bodySmall` 14 w600 `textSecondary`, icon 16 |
| R6 | ~~Thấp~~ rút lại | ~~Thiếu 4 ca test~~ — **nhận định sai**: cả 4 ca đã có, tên test xuống dòng nên grep lúc review bỏ sót. Ca "390: tabs…" chưa kiểm tab xã bị tắt khi chưa chọn tỉnh | Thêm ca kiểm tab xã tắt (390 + 1280) |
| R7 | Thấp | `PartnerSaveSummary.secondary` là `required`; plan ghi `Widget? secondary` (10-8o dùng). `PartnerCreateForm._resolvedTitle` lặp logic tiêu đề trang đã truyền vào (`title` luôn khác rỗng) | Đổi `secondary` thành tuỳ chọn; bỏ `_resolvedTitle`, `title` bắt buộc |
| R8 | Thấp (có sẵn) | Route `/partner/new` còn `state.extra as PartnerType?` → `extra` khác kiểu thì văng (Q7 chỉ sửa route sửa) | `state.extra is PartnerType ? … : PartnerType.person` |
| R9 | Thủ tục | Checkbox Task 0–5 chưa tick; "Kết quả" chưa ghi lệch ảnh chấp nhận (Task 5 Step 3) và ghi `dart analyze lib/features/partner …` thay vì `dart analyze lib test` (đã chạy lại, đạt) | Tick sau khi sửa R1–R6; ghi lệch chấp nhận (golden không có nền form sau hộp thoại, không thanh trạng thái 390, bóng đặc do `debugDisableShadows`, dữ liệu hộp trùng khác prototype) |

Ghi nhận, không cần sửa: bỏ các `Key('section_*')`, `tab_picker_step_*`, `item_province_*`, `item_ward_*` của sheet cũ ở partner — không test nào dùng (các `Key` cùng tên ở `core/widgets/address/` vẫn giữ). `›` trong hộp trùng màu `textMuted` theo Q10.

### Đã sửa sau review (2026-11-28)

| # | Kết quả | Sửa | Test |
|---|---|---|---|
| R1 | ✅ | `PartnerFormWideLayout`: `rightInset = max(space8, (maxWidth − 1100) / 2)` (bỏ `+ space8`). Ảnh 1280: thẻ 90–866, cột phải 890–1190 như prototype | `partner_form_shared_test` "1280 / 1440 / 1100 / 840: summary column sits 24 right of the cards, no overlap (R1)"; chụp lại golden |
| R2 | ✅ | `PartnerCreatePage(.edit)` thêm `onExit`; `_exit()` = `pop` nếu `canPop`, không thì `onExit` (cả khi chưa sửa và sau "Rời khỏi"). Router: `onExit` tạo → `go('/partner')`, sửa → `go('/partner/:id')`. Kèm cùng loại lỗi: `onCreated` / `onUpdated` không `pop` được thì `go('/partner/:id')` | `partner_create_page_test` "1280: opened directly (nothing to pop) — crumb and Rời khỏi call onExit (R2)" |
| R3 | ✅ | `partner_delivery_section_test` dựng `PartnerDeliveryFields` (host `_DeliveryHost`); xoá `partner_{role,person,organization,primary_contact,invoice,delivery}_section.dart`, `partner_outlined_field.dart` (grep `lib test` không còn ai dùng) | `partner_delivery_section_test` 6/6 |
| R4 | ✅ | `_showDuplicate`: `onBack: cubit.dismissDuplicate`; sau `await showPartnerDuplicate` gọi `dismissDuplicate()` (chỉ tác dụng khi còn `duplicate` — đóng bằng X / Esc / chạm nền) | `partner_create_form_test` "390 / 1280: closing the duplicate prompt clears duplicate state (R4)" |
| R5 | ✅ | Thẻ khoá: bỏ nền / đệm, icon 16, chữ 14 / 22 w600 `textSecondary` | golden 1280 |
| R6 | ✅ (rút lại) | Thêm ca tab xã tắt khi chưa chọn tỉnh | `partner_unit_picker_test` "390 / 1280: ward step is disabled until a province is chosen" |
| R7 | ✅ | `PartnerSaveSummary.secondary` tuỳ chọn; bỏ `_resolvedTitle`, `PartnerCreateForm.title` bắt buộc | test sẵn có (R1 dùng summary không có `secondary`) |
| R8 | ✅ | Route `/partner/new`: `state.extra is PartnerType ? … : PartnerType.person` | — |
| R9 | ✅ | Tick Step các Task; ghi lệch ảnh chấp nhận ở Kết quả | — |

Kiểm lại sau sửa: `flutter test test/features/partner` 494/494 xanh; `flutter test test/core/router` 10/10; `dart analyze lib test` 236 issue như trước, không có ở `features/partner` / `core/router`; `check_feature_imports` không thêm vi phạm. "Kiểm tay" để người dùng.
