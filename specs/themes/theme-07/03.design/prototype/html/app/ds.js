// Widget DS dùng chung cho mọi màn Theme 7 — chép từ theme-05/app/ds.js (2026-12-01, đổi t5- → t7-; bản đó chép từ Theme 4 / 2 / 3).
// Phần riêng Kho ở cuối tệp ("thêm cho Theme 7"). Số đo từ packages/c45_design_system/lib/src:
//   components/{v_button, v_input, v_text_field, v_text_area, v_search_bar, v_banner, v_card, v_app_bar, v_avatar,
//               v_empty_state, v_floating_action_button, v_checkbox, v_toast, v_adaptive_sheet, v_bottom_sheet}.dart
//   primitives/{v_chip, v_badge, v_icon_box, v_skeleton, v_divider}.dart, forms/{v_select, v_choice_list, v_phone_field}.dart
//   patterns/{v_field, v_page_scaffold, v_page_padding, v_list_detail_layout}.dart, theme/v_color_scheme.dart (tone → màu)
// Mỗi hàm trả về HTML; class tiền tố t7-, CSS ở styles/t5.css.
import { icon as sharedIcon } from '../shared/icons.js';
import { DESKTOP } from '../shared/shell.js';

export const esc = (s) => String(s ?? '').replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));

/** Icon riêng chưa có ở shared/icons.js (VIcons.straighten, refresh, powerOff, badgePercent, qrCode, fileCheck, receiptText, printer, share2). Không sửa shared/ để tránh đụng phiên khác. */
const LOCAL_ICONS = {
  ruler: '<path d="M21.3 15.3a2.4 2.4 0 0 1 0 3.4l-2.6 2.6a2.4 2.4 0 0 1-3.4 0L2.7 8.7a2.41 2.41 0 0 1 0-3.4l2.6-2.6a2.41 2.41 0 0 1 3.4 0Z"/><path d="m14.5 12.5 2-2"/><path d="m11.5 9.5 2-2"/><path d="m8.5 6.5 2-2"/><path d="m17.5 15.5 2-2"/>',
  powerOff: '<path d="M18.36 6.64A9 9 0 0 1 20.77 15"/><path d="M6.16 6.16a9 9 0 1 0 12.68 12.68"/><path d="M12 2v4"/><path d="m2 2 20 20"/>',
  badgePercent: '<path d="M3.85 8.62a4 4 0 0 1 4.78-4.77 4 4 0 0 1 6.74 0 4 4 0 0 1 4.78 4.78 4 4 0 0 1 0 6.74 4 4 0 0 1-4.77 4.78 4 4 0 0 1-6.75 0 4 4 0 0 1-4.78-4.77 4 4 0 0 1 0-6.76Z"/><path d="m15 9-6 6"/><path d="M9 9h.01"/><path d="M15 15h.01"/>',
  qrCode: '<rect width="5" height="5" x="3" y="3" rx="1"/><rect width="5" height="5" x="16" y="3" rx="1"/><rect width="5" height="5" x="3" y="16" rx="1"/><path d="M21 16h-3a2 2 0 0 0-2 2v3"/><path d="M21 21v.01"/><path d="M12 7v3a2 2 0 0 1-2 2H7"/><path d="M3 12h.01"/><path d="M12 3h.01"/><path d="M12 16v.01"/><path d="M16 12h1"/><path d="M21 12v.01"/><path d="M12 21v-1"/>',
  fileCheck: '<path d="M15 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V7Z"/><path d="M14 2v4a2 2 0 0 0 2 2h4"/><path d="m9 15 2 2 4-4"/>',
  receiptText: '<path d="M4 2v20l2-1 2 1 2-1 2 1 2-1 2 1 2-1 2 1V2l-2 1-2-1-2 1-2-1-2 1-2-1-2 1Z"/><path d="M14 8H8"/><path d="M16 12H8"/><path d="M13 16H8"/>',
  printer: '<path d="M6 18H4a2 2 0 0 1-2-2v-5a2 2 0 0 1 2-2h16a2 2 0 0 1 2 2v5a2 2 0 0 1-2 2h-2"/><path d="M6 9V3a1 1 0 0 1 1-1h10a1 1 0 0 1 1 1v6"/><rect x="6" y="14" width="12" height="8" rx="1"/>',
  share: '<circle cx="18" cy="5" r="3"/><circle cx="6" cy="12" r="3"/><circle cx="18" cy="19" r="3"/><line x1="8.59" x2="15.42" y1="13.51" y2="17.49"/><line x1="15.41" x2="8.59" y1="6.51" y2="10.49"/>',
  refresh: '<path d="M3 12a9 9 0 0 1 9-9 9.75 9.75 0 0 1 6.74 2.74L21 8"/><path d="M21 3v5h-5"/><path d="M21 12a9 9 0 0 1-9 9 9.75 9.75 0 0 1-6.74-2.74L3 16"/><path d="M8 16H3v5"/>',
  // đợt 3: VIcons.banknoteArrowDown, fileXCorner, error (Lucide circle-x), inventory (Lucide box — shared/icons.js `inventory` là hình khác).
  banknoteArrowDown: '<path d="M12 18H4a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h16a2 2 0 0 1 2 2v5"/><path d="m16 19 3 3 3-3"/><path d="M18 12h.01"/><path d="M19 16v6"/><path d="M6 12h.01"/><circle cx="12" cy="12" r="2"/>',
  fileXCorner: '<path d="M11 22H6a2 2 0 0 1-2-2V4a2 2 0 0 1 2-2h8a2.4 2.4 0 0 1 1.706.706l3.588 3.588A2.4 2.4 0 0 1 20 8v5"/><path d="M14 2v5a1 1 0 0 0 1 1h5"/><path d="m15 17 5 5"/><path d="m20 17-5 5"/>',
  circleX: '<circle cx="12" cy="12" r="10"/><path d="m15 9-6 6"/><path d="m9 9 6 6"/>',
  box: '<path d="M21 8a2 2 0 0 0-1-1.73l-7-4a2 2 0 0 0-2 0l-7 4A2 2 0 0 0 3 8v8a2 2 0 0 0 1 1.73l7 4a2 2 0 0 0 2 0l7-4A2 2 0 0 0 21 16Z"/><path d="m3.3 7 8.7 5 8.7-5"/><path d="M12 22V12"/>',
};
/** Icon Material (Flutter `Icons.*_outlined`, tô đặc) mà màn đổi/trả dùng lẫn với Lucide: inventory_2, local_pharmacy, image, search_off, error_outline. */
const MATERIAL_ICONS = {
  mInventory: 'M20 2H4c-1 0-2 .9-2 2v3.01c0 .72.43 1.34 1 1.69V20c0 1.1 1.1 2 2 2h14c.9 0 2-.9 2-2V8.7c.57-.35 1-.97 1-1.69V4c0-1.1-1-2-2-2zm-1 18H5V9h14v11zm1-13H4V4h16v3zM9 12h6v2H9z',
  mPharmacy: 'M21 5h-2.64l1.14-3.14L17.15 1l-1.46 4H3v2l2 6-2 6v2h18v-2l-2-6 2-6V5zm-3.9 8.63L18.89 19H5.11l1.79-5.37.21-.63-.21-.63L5.11 7h13.78l-1.79 5.37-.21.63.21.63zM13 9h-2v3H8v2h3v3h2v-3h3v-2h-3z',
  mImage: 'M19 5v14H5V5h14m0-2H5c-1.1 0-2 .9-2 2v14c0 1.1.9 2 2 2h14c1.1 0 2-.9 2-2V5c0-1.1-.9-2-2-2zm-4.86 8.86l-3 3.87L9 13.14 6 17h12l-3.86-5.14z',
  mSearchOff: 'M15.5 14h-.79l-.28-.27A6.47 6.47 0 0 0 16 9.5 6.5 6.5 0 0 0 9.5 3C6.08 3 3.28 5.64 3.03 9h2.02C5.3 6.75 7.18 5 9.5 5 11.99 5 14 7.01 14 9.5S11.99 14 9.5 14c-.17 0-.33-.03-.5-.05v2.02c.17.02.33.03.5.03 1.61 0 3.09-.59 4.23-1.57l.27.28v.79l5 4.99L20.49 19l-4.99-5zM6.47 10.82 4 13.29l-2.47-2.47-.71.71L3.29 14 .82 16.47l.71.71L4 14.71l2.47 2.47.71-.71L4.71 14l2.47-2.47z',
  mError: 'M11 15h2v2h-2zm0-8h2v6h-2zm.99-5C6.47 2 2 6.48 2 12s4.47 10 9.99 10C17.52 22 22 17.52 22 12S17.52 2 11.99 2zM12 20c-4.42 0-8-3.58-8-8s3.58-8 8-8 8 3.58 8 8-3.58 8-8 8z',
};
export const icon = (name, cls = '') => (MATERIAL_ICONS[name]
  ? `<svg class="icon ${cls}" viewBox="0 0 24 24" fill="currentColor" aria-hidden="true"><path d="${MATERIAL_ICONS[name]}"/></svg>`
  : LOCAL_ICONS[name]
  ? `<svg class="icon ${cls}" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">${LOCAL_ICONS[name]}</svg>`
  : sharedIcon(name, cls));

const spinner = (cls = '') => `<span class="t7-spin ${cls}" aria-hidden="true"></span>`;

/** VBreakpoints: < 600 mobile, < 1024 tablet, còn lại desktop. */
export const breakpoint = (w) => (w >= DESKTOP ? 'desktop' : w >= 600 ? 'tablet' : 'mobile');
/** VPageScaffold.defaultContentMaxWidth: mobile ∞, tablet 640, desktop 720 — tính theo bề ngang chỗ đặt (LayoutBuilder). */
export const columnMax = (w) => ({ mobile: Infinity, tablet: 640, desktop: 720 }[breakpoint(w)]);
/** VPageScaffold._gutter: tính theo MediaQuery (cửa sổ), không theo chỗ đặt — dùng đẩy nút nổi. */
export const fabGutter = (windowWidth) => {
  const max = columnMax(windowWidth);
  return max >= windowWidth ? 0 : (windowWidth - max) / 2;
};

/**
 * VButton. variant: primary | secondary | tertiary | link; tone 'danger' đổi màu (primary nền danger, tertiary chữ danger).
 * medium 44 (đệm ngang 16); small 36 (đệm 12) nhưng vùng chạm vẫn 44. Tắt → vDisabledOpacity 0.4. isLoading: vòng 20 + khe 8.
 * tertiary: nền trong, chữ textBrand (#26612F); foregroundColor ghi đè chữ (fg: 'primary').
 */
export function button(label, { variant = 'primary', tone = '', size = 'medium', full = false, loading = false, disabled = false, fg = '', attrs = '', cls = '' } = {}) {
  const c = ['t7-btn', `t7-btn--${variant}`, tone ? `t7-btn--${tone}` : '', size === 'small' ? 't7-btn--sm' : '', full ? 't7-btn--full' : '', fg ? `t7-btn--fg-${fg}` : '', cls].filter(Boolean).join(' ');
  return `<button type="button" class="${c}"${disabled || loading ? ' disabled' : ''} ${attrs}>${loading ? spinner('t7-spin--btn') : ''}<span>${esc(label)}</span></button>`;
}

/** VFieldLabel: headingH4 14/20 w600 textPrimary + " *" danger, khe 8 dưới. */
export const fieldLabel = (text, required = false) => `<span class="t7-label">${esc(text)}${required ? '<i aria-hidden="true"> *</i>' : ''}</span>`;
/** VFieldError: khe 8 + bodySmall danger. */
export const fieldError = (text) => `<span class="t7-error">${esc(text)}</span>`;

/** VTextField / VPhoneField (VInput): ô 44, đệm ngang 12, viền 1 borderInput, bo 8, nền surface; invalid → viền + chữ danger; tắt → borderDefault + mờ. */
export function input({ value = '', hint = '', invalid = false, disabled = false, prefix = '', suffix = '' } = {}) {
  const c = ['t7-input', invalid ? 'is-invalid' : '', disabled ? 'is-disabled' : ''].filter(Boolean).join(' ');
  return `<span class="${c}">${prefix}<input type="text" value="${esc(value)}" placeholder="${esc(hint)}"${disabled ? ' disabled' : ''} aria-invalid="${invalid}">${suffix}</span>`;
}

/**
 * VTextArea: cao = minLines × dòng + đệm dọc. Thường: đệm 8 ngang / 12 dọc, dòng 22 (bodyDefault).
 * isDense (PartnerCompactMultilineTextField): đệm 4 / 8, chữ 14 cao 1.2 → dòng 16.8.
 */
export function textArea({ value = '', hint = '', minLines = 3, dense = false, invalid = false } = {}) {
  const line = dense ? 16.8 : 22;
  const h = minLines * line + (dense ? 16 : 24);
  return `<span class="t7-textarea${dense ? ' t7-textarea--dense' : ''}${invalid ? ' is-invalid' : ''}" style="min-height:${h}px"><textarea placeholder="${esc(hint)}" rows="${minLines}">${esc(value)}</textarea></span>`;
}

/** VField(label + control + lỗi). */
export function field({ label, required = false, control, error = null }) {
  return `<div class="t7-field${error ? ' is-invalid' : ''}">${label ? fieldLabel(label, required) : ''}${control}${error ? fieldError(error) : ''}</div>`;
}

/** VSelect: 44, chữ bodyDefault (đệm trái 16), hộp mũi tên VIconBox 40 (arrowDropDown, textMuted) bên phải; viền borderInput. */
export function select({ value = '', hint = 'Chọn...' } = {}) {
  return `<button type="button" class="t7-select${value ? ' has-value' : ''}"><span>${esc(value || hint)}</span><i class="t7-select__arrow">${icon('chevronDown')}</i></button>`;
}

/**
 * VSearchBar (outlined) = VInput: 44, đệm 12, viền borderInput; tiền tố kính lúp 20 textSecondary + khe 1 + affixGap 4.
 * suffix: nút xoá (IconButton 48, VIcons.close 20 textSecondary) khi có chữ.
 */
export function searchBar({ value = '', hint = '', clear = false, focused = false } = {}) {
  const x = clear ? `<button type="button" class="t7-search__clear" aria-label="Xóa tìm kiếm">${icon('close')}</button>` : '';
  return `<label class="t7-search${focused ? ' is-focus' : ''}">${icon('search')}<input type="search" value="${esc(value)}" placeholder="${esc(hint)}">${x}</label>`;
}

/**
 * VChip: đệm 12 / 6 (onRemove → phải 4), bo pill, viền 1 theo tone, chữ bodySmall 13/20 w600.
 * tone → (nền, viền, chữ): neutral (surfaceAlt, borderStrong, textPrimary) · primary (surfaceBrand, borderBrand, textBrand) · success (successBg, success, success).
 * icon: cao ≤ dòng chữ (16), khe 8. onRemove: khe 4 + × cỡ dòng; ô bọc cao tối thiểu 44.
 */
export function chip(label, { tone = 'neutral', ic = '', remove = false, full = false } = {}) {
  const inner = `${ic ? `<i class="t7-chip__icon">${icon(ic)}</i>` : ''}<span>${esc(label)}</span>${remove ? `<i class="t7-chip__x">${icon('close')}</i>` : ''}`;
  return `<button type="button" class="t7-chip t7-chip--${tone}${remove ? ' t7-chip--remove' : ''}${full ? ' t7-chip--full' : ''}" aria-pressed="${tone === 'primary'}">${inner}</button>`;
}

/** VBadge (soft): nền + chữ theo tone; thường đệm 10 / 6 chữ bodySmall w600; isSmall đệm 8 / 2 chữ caption 12/18 w600. */
export const badge = (label, { tone = 'neutral', small = false } = {}) => `<span class="t7-badge t7-badge--${tone}${small ? ' t7-badge--sm' : ''}">${esc(label)}</span>`;

/**
 * VIconBox: hộp size (mặc định 40), icon iconSize (20), bo 12 (VRadius.iconBox) hoặc tròn.
 * Chữ (label) thay icon: size < 56 → bodyDefault w600 cỡ iconSize.
 */
export function iconBox({ ic = '', label = '', size = 40, iconSize = 20, cls = '', circle = false, radius = null } = {}) {
  const style = `width:${size}px;height:${size}px;font-size:${iconSize}px${radius != null ? `;border-radius:${radius}px` : ''}`;
  return `<span class="t7-ibox${circle ? ' t7-ibox--circle' : ''} ${cls}" style="${style}" aria-hidden="true">${label ? `<b>${esc(label)}</b>` : icon(ic)}</span>`;
}

/** VAvatar._initialsFrom: 1 từ → chữ đầu; nhiều từ → chữ đầu từ đầu + chữ đầu từ cuối, viết hoa. */
export function initials(name) {
  const words = String(name).trim().split(/\s+/);
  if (!words.length || !words[0]) return '?';
  if (words.length === 1) return words[0].slice(0, 1).toUpperCase();
  return `${words[0].slice(0, 1)}${words[words.length - 1].slice(0, 1)}`.toUpperCase();
}
/** VAvatar(name, textSize 14): VIconBox tròn 40, tone success → nền successBg, chữ success. */
export const avatar = (name) => iconBox({ label: initials(name), size: 40, iconSize: 14, circle: true, cls: 't7-ibox--success' });

/** VBanner: bo 12, viền 1 accent, đệm 16; icon 20 + khe 12 + tiêu đề labelDefault accent; mô tả bodySmall textPrimary lùi 32. */
const BANNER_ICON = { info: 'info', success: 'checkCircle', warning: 'alert', error: 'error' };
export function banner(status, title, description = '', { footer = '', trailing = '' } = {}) {
  return `<div class="t7-banner t7-banner--${status}" role="${status === 'error' ? 'alert' : 'status'}">
    <div class="t7-banner__head">${icon(BANNER_ICON[status])}<b${trailing ? ' class="t7-grow"' : ''}>${esc(title)}</b>${trailing ? `<span class="t7-banner__trail">${trailing}</span>` : ''}</div>${description ? `<p>${esc(description).replace(/\n/g, '<br>')}</p>` : ''}${footer ? `<div class="t7-banner__footer">${footer}</div>` : ''}</div>`;
}

/** VCard (subtle): viền 1 borderStrong, bo 12, nền surface, đệm 16; isSelected → nền surfaceBrand, viền borderBrand. */
export const card = (inner, { selected = false, cls = '', pad = true } = {}) => `<div class="t7-card${pad ? ' t7-card--pad' : ''}${selected ? ' is-selected' : ''} ${cls}">${inner}</div>`;

/**
 * VEmptyState: đệm 24, nội dung canh giữa (cả dọc khi có chiều cao); VEmptyHeader tối đa 360, khe: sau phần tử 1 = 16, sau đó = 4.
 * VEmptyMedia: VIconBox 64 (icon 28), bo 16, nền surfaceAlt + icon textSecondary; tone danger → dangerBg + danger.
 * VEmptyTitle: headingH3 18/26 w700 canh giữa (tone danger → chữ danger). VEmptyDescription: bodyDefault textSecondary canh giữa.
 * header: mảng phần tử đã dựng (media / title / desc / gap(n)).
 */
export function emptyState({ header, content = '', tone = '', bg = '', fill = true, cls = '' }) {
  const items = header.map((h, i) => (i === 0 ? h : `<i class="t7-gap" style="height:${i === 1 ? 16 : 4}px"></i>${h}`)).join('');
  return `<div class="t7-empty${tone ? ` t7-empty--${tone}` : ''}${bg ? ` t7-empty--${bg}` : ''}${fill ? ' t7-empty--fill' : ''} ${cls}"><div class="t7-empty__inner"><div class="t7-empty__head">${items}</div>${content}</div></div>`;
}
export const emptyMedia = (ic) => iconBox({ ic, size: 64, iconSize: 28.16, radius: 16, cls: 't7-empty__media' });
export const emptyTitle = (text) => `<h2 class="t7-empty__title">${esc(text).replace(/\n/g, '<br>')}</h2>`;
export const emptyDesc = (text) => `<p class="t7-empty__desc">${esc(text).replace(/\n/g, '<br>')}</p>`;
export const gap = (h) => `<i class="t7-gap" style="height:${h}px"></i>`;

/** VSkeleton: khối màu (ở đây borderDefault) bo theo tham số, nhấp nháy độ mờ. */
export const skeleton = (h, { radius = 12, w = '100%' } = {}) => `<span class="t7-skel" style="height:${h}px;width:${w};border-radius:${radius}px" aria-hidden="true"></span>`;

/** VFloatingActionButton: tròn 56, nền (ở đây backgroundColor = success), bóng e2, icon 28 trắng. Vị trí: Scaffold endFloat (lề 16). */
export const fab = (ic, label, style = '') => `<button type="button" class="t7-fab" aria-label="${esc(label)}" style="${style}">${icon(ic)}</button>`;

/** VCheckbox(label): Checkbox Material 48 (ô 18, bo 4, viền 1 borderInput; bật → nền primary + dấu trắng) + khe 8 + bodyDefault textPrimary; đệm dọc 4. */
export const checkbox = (label, checked) => `<button type="button" class="t7-check" role="checkbox" aria-checked="${checked}"><span class="t7-check__hit"><span class="t7-check__box${checked ? ' is-on' : ''}">${checked ? icon('check') : ''}</span></span><span>${esc(label)}</span></button>`;

/** VChoiceListTile (một lựa chọn): Radio Material 48 (vòng 20) + nhãn bodyDefault w600; đệm dọc 8; khe dưới 12. */
export const radioList = (choices, selected) => `<div class="t7-choices" role="radiogroup">${choices.map((c) => `<button type="button" class="t7-choice" role="radio" aria-checked="${c === selected}"><span class="t7-choice__hit"><span class="t7-radio${c === selected ? ' is-on' : ''}"></span></span><span>${esc(c)}</span></button>`).join('')}</div>`;

/** VDivider: 1 borderDefault. */
export const divider = () => '<hr class="t7-divider">';

/**
 * VAppBar: toolbar 56 + gạch 1 borderDefault, nền surface, tiêu đề headingH3 w700 trái (khoảng giữa 16).
 * subtitle → preferredSize 64: tiêu đề + khe 2 + caption 12/18 textSecondary.
 * back: nút ← 48 (VIcons.chevronLeft 24); leading: HTML tự dựng (ô 56).
 */
export function appBar(title, { subtitle = '', back = false, leading = '', center = false, actions = '' } = {}) {
  const lead = leading ? `<span class="t7-appbar__lead">${leading}</span>` : back ? `<span class="t7-appbar__lead"><button type="button" class="t7-appbar__back" aria-label="Quay lại">${icon('chevronLeft')}</button></span>` : '';
  return `<header class="t7-appbar${subtitle ? ' t7-appbar--sub' : ''}${lead ? ' has-lead' : ''}${center ? ' t7-appbar--center' : ''}">
    ${lead}
    <div class="t7-appbar__titles"><h1 class="t7-appbar__title">${esc(title)}</h1>${subtitle ? `<p class="t7-appbar__sub">${esc(subtitle)}</p>` : ''}</div>
    ${actions ? `<span class="t7-appbar__actions">${actions}</span>` : ''}
  </header>`;
}

/**
 * Thanh chuyển mục iPhone (thay hàng tab của trang Kho web): dải trắng dưới app bar, viên cuộn ngang, viên đang mở nền đậm.
 * Báo cáo: Nhập – xuất – tồn | Lãi gộp | Nhập hàng theo NCC (chỉ chủ); Giá trị kho: Giá vốn | Chương trình NCC.
 */
export const mobileSwitch = (items, on) => `<nav class="t7msw" role="tablist">${items.map((t, i) => `<button type="button" role="tab" aria-selected="${i === on}"${i === on ? ' class="is-on"' : ''}>${esc(t)}</button>`).join('')}</nav>`;
/** Trang iPhone của mục có thanh chuyển, ca đang tải / lỗi / trống: app bar tên mục + ← "Quay về Kho" + thanh viên + thân (+ đáy). */
export const mobileTabPage = (title, sw, body, { cls = '', bottom = '' } = {}) => `<div class="t7-page${cls ? ` ${cls}` : ''}">${appBar(title, { leading: `<button type="button" class="t7-appbar__back" aria-label="Quay về Kho">${icon('arrowLeft')}</button>` })}${sw}${body}${bottom}</div>`;
export const closeBtn = () => `<button type="button" class="t7-appbar__back" aria-label="Đóng">${icon('close')}</button>`;
export const REPORT_TABS = ['Nhập – xuất – tồn', 'Lãi gộp', 'Nhập hàng theo NCC'];
export const VALUE_TABS = ['Giá vốn', 'Chương trình NCC'];

/**
 * VPageScaffold: nền background (canvas), VAppBar hết bề ngang, thân trong cột columnMax(chỗ đặt) canh giữa.
 * fab: HTML nút nổi đặt góc dưới phải (Scaffold endFloat: lề 16) + đệm phải = gutter theo cửa sổ.
 */
export function scaffold({ appbar, body, bottomBar = '', fabHtml = '', placeWidth, windowWidth, cls = '' }) {
  const max = columnMax(placeWidth);
  const col = Number.isFinite(max) ? `max-width:${max}px` : '';
  const fabWrap = fabHtml ? `<div class="t7-fabpos" style="right:${16 + fabGutter(windowWidth)}px">${fabHtml}</div>` : '';
  return `<div class="t7-page ${cls}">${appbar}
    <div class="t7-body"><div class="t7-col" style="${col}">${body}</div></div>
    ${bottomBar ? `<footer class="t7-bottombar"><div class="t7-col" style="${col}">${bottomBar}</div></footer>` : ''}
    ${fabWrap}
  </div>`;
}

/**
 * VToast trong SnackBar floating: lề SnackBar 15 + lề VToast 16 → kéo hết bề ngang chỗ có ScaffoldMessenger.
 * Chỉ hiện `message`. Nền toastSurface, bo 16, icon tròn 26, chữ bodyDefault w600 trắng, nút đóng 44.
 */
const TOAST_ICON = { success: 'check', danger: 'error', info: 'info', warning: 'alert' };
export function toast(type, title, message, { bottom = 14, left = 0, width = null } = {}) {
  const pos = width != null ? `left:${left + 31}px;width:${width - 62}px;right:auto` : '';
  return `<div class="t7-toast t7-toast--${type}" role="status" aria-label="${esc(title)}" style="bottom:${bottom}px;${pos}">
    <span class="t7-toast__icon">${icon(TOAST_ICON[type])}</span>
    <span class="t7-toast__msg">${esc(message || title)}</span>
    <button type="button" class="t7-toast__close" aria-label="Đóng">${icon('close')}</button>
  </div>`;
}

/**
 * showVAdaptiveSheet: cửa sổ < 1024 → VBottomSheet (tay kéo 36 × 4 lề dọc 8, bo trên 16, cao tối đa 95%; có title: H3 w700 đệm 16 / 8 + VDivider;
 * nội dung trong SafeArea → iPhone thêm 34 đáy). ≥ 1024 → VSheetDialog (rộng ≤ 480, cao ≤ 85%):
 *   có title: hàng đệm 16 / 8 / 8 / 8 = tiêu đề H3 w700 + nút Đóng 48, VDivider, nội dung cuộn không đệm;
 *   không title: nội dung đệm 16 / 24 / 16 / 16 + nút Đóng 48 ở (8, 8).
 */
export function adaptiveSheet(windowWidth, body, { title = '', label = '' } = {}) {
  const name = esc(label || title);
  if (windowWidth >= DESKTOP) {
    if (title) {
      return `<div class="sh-scrim sh-scrim--dialog"><section class="t7-dialog" role="dialog" aria-modal="true" aria-label="${name}">
        <div class="t7-dialog__head"><h2>${esc(title)}</h2><button type="button" class="t7-icon-btn" aria-label="Đóng">${icon('close')}</button></div>${divider()}
        <div class="t7-dialog__scroll">${body}</div></section></div>`;
    }
    return `<div class="sh-scrim sh-scrim--dialog"><section class="t7-dialog" role="dialog" aria-modal="true" aria-label="${name}">
      <div class="t7-dialog__body">${body}</div>
      <button type="button" class="t7-dialog__close t7-icon-btn" aria-label="Đóng">${icon('close')}</button></section></div>`;
  }
  return `<div class="sh-scrim sh-scrim--sheet"><section class="t7-sheet" role="dialog" aria-modal="true" aria-label="${name}"><div class="sh-sheet__handle" aria-hidden="true"></div>
    ${title ? `<h2 class="t7-sheet__title">${esc(title)}</h2>${divider()}` : ''}<div class="t7-sheet__body">${body}</div></section></div>`;
}

/** Vòng tải giữa màn. material: CircularProgressIndicator (36, nét 4, primary); không: VLoading 40. */
export const centerLoading = ({ material = false } = {}) => `<div class="t7-center">${spinner(material ? 't7-spin--material' : 't7-spin--40')}</div>`;

// ---------------------------------------------------------------- thêm cho Theme 2 (giữ nguyên)

/**
 * VSwitch (Switch M3: rãnh 52 × 32, núm 16 tắt / 24 bật, trắng; tắt nền borderInput, bật nền primary; vùng chạm 60 × 48).
 * label: Row(spaceBetween)[Flexible(Text bodyDefault textPrimary), switch], đệm dọc 4. Tắt → vDisabledOpacity 0.4.
 */
export function vswitch(on, { disabled = false, label = '' } = {}) {
  const sw = `<span class="t7-switch-hit"><span class="t7-switch${on ? ' is-on' : ''}"><i></i></span></span>`;
  if (!label) return `<span class="t7-switch-wrap${disabled ? ' is-disabled' : ''}" role="switch" aria-checked="${on}">${sw}</span>`;
  return `<span class="t7-switch-row${disabled ? ' is-disabled' : ''}" role="switch" aria-checked="${on}"><span>${esc(label)}</span>${sw}</span>`;
}

/** Hậu tố chữ của InputDecoration (VMoneyField 'đ', VNumberField '%'): bodyDefault textSecondary. */
export const suffixText = (t) => `<span class="t7-input__suffix">${esc(t)}</span>`;

/**
 * VTextArea có maxLength + showCounter: đệm đáy cộng thêm 16, bộ đếm "n/max" bodySmall textSecondary ở (phải 12, đáy 8).
 * minLines (mặc định 2) / maxLines; dòng 22, đệm 8 ngang / 12 dọc.
 */
export function textAreaCounter({ value = '', hint = '', lines = 4, max = 500, invalid = false } = {}) {
  const h = lines * 22 + 24 + 16;
  return `<span class="t7-textarea t7-textarea--counter${invalid ? ' is-invalid' : ''}" style="min-height:${h}px"><textarea placeholder="${esc(hint)}" rows="${lines}">${esc(value)}</textarea><b class="t7-textarea__count">${value.length}/${max}</b></span>`;
}

// ---------------------------------------------------------------- thêm cho Theme 4 (giữ nguyên)

/**
 * showVBottomSheet (không phải showVAdaptiveSheet): showModalBottomSheet M3 → mọi khổ đều là sheet đáy;
 * BottomSheet M3 mặc định maxWidth 640 → web 1280: sheet 640 canh giữa đáy cửa sổ. VBottomSheet: tay kéo 36 × 4 lề dọc 8 (màu borderStrong;
 * tone danger → danger, primary → primary, tone khác giữ borderStrong), bo trên 16, cao ≤ 95%; có title → H3 w700 đệm 16 / 8 + VDivider.
 * Nội dung trong SafeArea(top: false) → iPhone thêm 34 đáy. Route /sales/* (trừ /orders) nằm ngoài khung nên sheet phủ cả màn ở cả hai khổ.
 * height: SizedBox cố định của nội dung (SG-03 = 1/3 màn, SG-04 = 72% màn).
 */
export function bottomSheet(body, { title = '', label = '', tone = '', height = null } = {}) {
  const h = height != null ? ` style="height:${Math.round(height)}px"` : '';
  return `<div class="sh-scrim sh-scrim--sheet t7-m3scrim"><section class="t7-sheet t7-m3sheet" role="dialog" aria-modal="true" aria-label="${esc(label || title || 'Bottom sheet')}"><div class="sh-sheet__handle${tone ? ` t7-handle--${tone}` : ''}" aria-hidden="true"></div>
    ${title ? `<h2 class="t7-sheet__title">${esc(title)}</h2>${divider()}` : ''}<div class="t7-sheet__body${height != null ? ' t7-sheet__body--fixed' : ''}"${h}>${body}</div></section></div>`;
}

/** VSection: tiêu đề headingH3 18/26 w600 (không ép w700) + khe 8 + nội dung. */
export const section = (title, inner) => `<section class="t7-section"><h2 class="t7-section__title">${esc(title)}</h2>${inner}</section>`;

/**
 * VDatePicker: VFieldLabel + ô 44 (đệm ngang 12, viền borderInput, bo 8, nền surface), icon lịch 20 textMuted bên TRÁI + khe 8,
 * chữ bodyDefault (có giá trị → textPrimary; trống → hint textMuted).
 */
export function datePicker({ label, value = '', hint = '', required = false }) {
  return `<div class="t7-field">${label ? fieldLabel(label, required) : ''}<button type="button" class="t7-date${value ? ' has-value' : ''}">${icon('calendar')}<span>${esc(value || hint)}</span></button></div>`;
}

/** VMoneyField: VFieldLabel + VInput 44, chữ monoNumeric 14/20 w600 canh trái, hậu tố "đ" textSecondary. */
export function moneyField({ label, value = '', required = false, hint = '' }) {
  return field({ label, required, control: `<span class="t7-input t7-input--mono"><input type="text" inputmode="numeric" value="${esc(value)}" placeholder="${esc(hint)}">${suffixText('đ')}</span>` });
}

/** VTextField có suffixIcon chevronRight 20 textMuted (ô chọn của form). Tắt → borderDefault + mờ 0.4. */
export function pickerField({ label, value = '', hint = '', required = false, disabled = false }) {
  const c = ['t7-input', 't7-input--picker', disabled ? 'is-disabled' : ''].filter(Boolean).join(' ');
  return `<div class="t7-field${disabled ? ' is-disabled' : ''}">${fieldLabel(label, required)}<span class="${c}"><input type="text" readonly value="${esc(value)}" placeholder="${esc(hint)}"${disabled ? ' disabled' : ''}><i class="t7-input__chev">${icon('chevronRight')}</i></span></div>`;
}

/** VRadio (Radio Material 48, vòng 20; chọn → primary). */
export const radio = (on) => `<span class="t7-choice__hit"><span class="t7-radio${on ? ' is-on' : ''}"></span></span>`;

/** Ô chữ có bộ đếm tự vẽ (sheet "Lưu thay đổi?"): VTextArea minLines 3 không maxLength + caption "n/200" textMuted canh phải dưới. */
export function textAreaPlain({ value = '', hint = '', lines = 3 } = {}) {
  const h = lines * 22 + 24;
  return `<span class="t7-textarea" style="min-height:${h}px"><textarea placeholder="${esc(hint)}" rows="${lines}">${esc(value)}</textarea></span>`;
}

// ---------------------------------------------------------------- thêm cho Theme 7 (Bán hàng)

/** VButton size large: controlHeightLarge 52, đệm ngang 24 (VSpacing.space6). Dùng ở sheet xoá nháp (mật độ thường) và bàn phím số. */
export const buttonLg = (label, opts = {}) => button(label, { ...opts, cls: `t7-btn--lg ${opts.cls || ''}` });

/**
 * VTabs + VTabsList(line) + VTabsTrigger: hàng Expanded chia đều, gạch đáy 1 borderDefault; trigger đệm 16 / 12, chữ bodyDefault 14/22 w600;
 * chọn → màu tone (success = primary xanh) + gạch chỉ báo 2; chưa chọn → textSecondary, gạch trong suốt.
 */
export function tabs(labels, selected) {
  return `<div class="t7-tabs" role="tablist">${labels.map((l, i) => `<button type="button" role="tab" class="t7-tab${i === selected ? ' is-on' : ''}" aria-selected="${i === selected}">${esc(l)}</button>`).join('')}</div>`;
}

/**
 * VCardHeader(title: VCardTitle, action): đệm 16 / 16 / 16 / 8; VCardTitle = headingH4 14/20 w600 + (khe 4 + mô tả bodySmall textSecondary);
 * action canh phải giữa, khe 8. VCardContent: đệm 16 hai bên + đáy, đỉnh 0.
 */
export function cardHeader({ title, desc = '', action = '', pad = '' }) {
  return `<div class="t7-chead"${pad ? ` style="padding:${pad}"` : ''}><div class="t7-chead__t"><b>${esc(title)}</b>${desc ? `<span>${esc(desc)}</span>` : ''}</div>${action ? `<span class="t7-chead__a">${action}</span>` : ''}</div>`;
}
export const cardContent = (inner) => `<div class="t7-ccontent">${inner}</div>`;

/**
 * VSegmentedControl: cao 44 (controlHeightMedium), nền surfaceAlt, viền 1 borderDefault, bo 8 + 4; thumb lùi 4;
 * mỗi đoạn đệm ngang 8, chọn → nền surface, viền borderStrong, bóng e1, chữ màu tone (success); chưa chọn chữ textSecondary. Chữ actionDefault 14/20 w600.
 */
export function segmented(labels, selected) {
  return `<div class="t7-seg" role="radiogroup">${labels.map((l, i) => `<button type="button" role="radio" class="t7-seg__item${i === selected ? ' is-on' : ''}" aria-checked="${i === selected}"><span>${esc(l)}</span></button>`).join('')}</div>`;
}

/** VFieldDescription: khe 8 + bodySmall textSecondary. */
export const fieldDesc = (text) => `<span class="t7-fdesc">${esc(text)}</span>`;

/** VRadio(label): Radio Material 48 + khe 8 + bodyDefault (14/22 w500) textPrimary. */
export const radioLabel = (label, on) => `<span class="t7-radiol" role="radio" aria-checked="${on}">${radio(on)}<span>${esc(label)}</span></span>`;

/**
 * showVNumericKeypadSheet: showModalBottomSheet (M3, web rộng ≤ 640) với nội dung tự vẽ — KHÔNG phải VBottomSheet:
 * nền surface bo trên 16, đệm 16 / 12 / 16 / 16 (+ vùng an toàn đáy); tay kéo 48 × 4 màu borderDefault (sheet khác 36 × 4 borderStrong);
 * khe 8; tiêu đề headingH3 (w600, không ép w700); đơn vị bodySmall textSecondary; khe 8; ô hiển thị VInput đệm 16 / 20, chữ headingH1 canh giữa
 * (tiền có hậu tố "đ" headingH2 textMuted, nhóm nghìn bằng dấu phẩy); khe 8; lưới 4 × 3 phím VCard cao 52 viền borderDefault, khe 8;
 * phím trái dưới: tiền "000", số lượng không thập phân → trống; khe 8; "Hủy" | "Lưu" large 52.
 */
export function keypadSheet({ title, unit, value, money = false, decimal = false }) {
  const bl = money ? '000' : decimal ? '.' : '';
  const keys = ['1', '2', '3', '4', '5', '6', '7', '8', '9', bl, '0', '⌫'];
  const grid = keys.map((k) => `<span class="t7-key${k === '' ? ' is-blank' : ''}${['000', '⌫', '.'].includes(k) ? ' is-special' : ''}">${esc(k)}</span>`).join('');
  return `<div class="sh-scrim sh-scrim--sheet t7-m3scrim"><section class="t7-keypad t7-m3sheet" role="dialog" aria-modal="true" aria-label="${esc(title)}">
    <i class="t7-keypad__handle" aria-hidden="true"></i>
    <h2 class="t7-keypad__title">${esc(title)}</h2><p class="t7-keypad__unit">${esc(unit)}</p>
    <div class="t7-keypad__display"><span>${esc(value)}</span>${money ? '<em>đ</em>' : ''}</div>
    <div class="t7-keypad__grid">${grid}</div>
    <div class="t7-row2 t7-row2--8">${buttonLg('Hủy', { variant: 'secondary', full: true })}${buttonLg('Lưu', { full: true })}</div>
  </section></div>`;
}

/** VLoading cỡ 18 nét 2 (hậu tố ô tìm khi đang tải). */
export const smallLoading = () => '<span class="t7-spin t7-spin--18" aria-label="Đang tải"></span>';

// ---------------------------------------------------------------- thêm cho Theme 7 (Kho)
// Nguồn: components/{v_list_row, v_quick_action_button, v_table, v_stock_row, v_key_value_row}.dart, primitives/v_badge.dart (showDot),
// apps/erp/lib/features/inventory/presentation/patterns/{inventory_layout, inventory_states, inventory_footer, k7_edit_cell}.dart

/** VButton có icon đầu (leading): icon 18 + khe 8. */
export const buttonIcon = (label, ic, opts = {}) => button(label, opts).replace('<span>', `${icon(ic)}<span>`);

/** VBadge showDot: chấm 8 (hollowDot → vòng viền 2, nền trong) + khe 4 trước chữ. tone neutralAlt = StockIndicatorBadge "Chưa có ngưỡng tồn" (nền surfaceAlt ← borderDefault). */
export const dotBadge = (label, { tone = 'neutral', hollow = false, small = false } = {}) =>
  `<span class="t7-badge t7-badge--${tone}${small ? ' t7-badge--sm' : ''}"><i class="t7-dot${hollow ? ' t7-dot--hollow' : ''}" aria-hidden="true"></i>${esc(label)}</span>`;

/**
 * VListRow. asCard: viền 1 borderDefault bo 12 nền surface, đệm 14 / 12, cao tối thiểu 64; thường: đệm 12 / 8, cao ≥ 44.
 * leading: VIconBox 36 (icon 20) nền surfaceBrand icon primary bo 8 · bare: icon 24 textPrimary · circle {bg, fg}: tròn 32 icon 18.
 * Tiêu đề bodyDefault w600; phụ đề khe 2 + bodySmall textSecondary; below khe 4. trailing khe 8; navigation → khe 8 + chevron 20 textSecondary.
 */
export function listRow({ title, subtitle = '', below = '', lead = '', bare = false, circle = null, trailing = '', nav = true, asCard = false, disabled = false, selected = false, minH = null, cls = '' }) {
  let leadHtml = '';
  if (lead && bare) leadHtml = `<span class="t7-lrow__bare">${icon(lead)}</span>`;
  else if (lead && circle) leadHtml = `<span class="t7-lrow__circle" style="background:${circle.bg};color:${circle.fg}">${icon(lead)}</span>`;
  else if (lead) leadHtml = `<span class="t7-lrow__box">${icon(lead)}</span>`;
  const c = ['t7-lrow', asCard ? 't7-lrow--card' : '', disabled ? 't7-dim' : '', selected ? 'is-selected' : '', cls].filter(Boolean).join(' ');
  const style = minH != null ? ` style="min-height:${minH}px"` : '';
  return `<div class="${c}" role="button"${style}>${leadHtml}<div class="t7-lrow__text"><b>${esc(title)}</b>${subtitle ? `<span>${esc(subtitle)}</span>` : ''}${below ? `<div class="t7-lrow__below">${below}</div>` : ''}</div>${trailing ? `<span class="t7-lrow__trail">${trailing}</span>` : ''}${nav ? `<i class="t7-lrow__chev">${icon('chevronRight')}</i>` : ''}</div>`;
}

/** VQuickActionButton: ≥ 86 cao, đệm 14, viền borderDefault bo 12; ô icon 32 bo 10 nền #EDF6FF icon 20 primary; khe 10; nhãn 14 w600 cao 1.35, một dòng. */
export const quickAction = (label, ic, { disabled = false } = {}) =>
  `<button type="button" class="t7-qa${disabled ? ' t7-dim' : ''}"${disabled ? ' disabled' : ''}><span class="t7-qa__icon">${icon(ic)}</span><b>${esc(label)}</b></button>`;

/**
 * VTable (K7Table web): Table, viền dưới + giữa dòng borderDefault; hàng đầu gạch borderStrong; ô đệm 12 / 8.
 * Đầu cột: caption 12/18 w700 textSecondary VIẾT HOA (numeric → canh phải). selected → nền surfaceBrand. cols: [{label, numeric, w}].
 */
export function table(cols, rows, { selected = -1, cls = '' } = {}) {
  const colgroup = cols.some((c) => c.w) ? `<colgroup>${cols.map((c) => `<col${c.w ? ` style="width:${c.w}"` : ''}>`).join('')}</colgroup>` : '';
  const head = `<tr>${cols.map((c) => `<th${c.numeric ? ' class="is-num"' : ''}>${esc(c.label).toUpperCase()}</th>`).join('')}</tr>`;
  const body = rows.map((r, i) => `<tr${i === selected ? ' class="is-selected"' : ''}>${r.map((cell, j) => `<td${cols[j].numeric ? ' class="is-num"' : ''}>${cell}</td>`).join('')}</tr>`).join('');
  return `<table class="t7-table ${cls}">${colgroup}<thead>${head}</thead><tbody>${body}</tbody></table>`;
}

/** VStockRow: VListRow asCard cao ≥ 64, trailing = số lượng mono 16/22 w700 + (khe 4 + badge) canh phải. */
export const stockRow = ({ title, subtitle, quantity, badgeHtml = '' }) => listRow({
  title, subtitle, asCard: true, minH: 64,
  trailing: `<span class="t7-qty"><b class="t7-mono">${esc(quantity)}</b>${badgeHtml}</span>`,
});

/** VKeyValueRow: đệm 12 / 8; nhãn bodyDefault textSecondary (flex 2) | khe 8 | giá trị (flex 3, canh phải) bodyDefault w500 hoặc monoNumeric. */
export const kvRow = (label, value, { mono = false, strong = false } = {}) =>
  `<div class="t7-kv${strong ? ' t7-kv--strong' : ''}"><span>${esc(label)}</span><b class="${mono ? 't7-mono' : ''}">${esc(value)}</b></div>`;
/** VKeyValueGroup: hộp viền borderDefault bo 12, các dòng cách bằng gạch borderDefault 50%. */
export const kvGroup = (rows) => `<div class="t7-kvg">${rows.join('<hr>')}</div>`;

/**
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

/** InventoryLoading: khối VSkeleton theo loại (heading 24 r4 · card 96 r12 · row 64 r12 · search 44 r12 · text 13 r4), khe 12. */
const SKEL = { heading: [24, 4], card: [96, 12], row: [64, 12], search: [44, 12], text: [13, 4] };
export const invLoading = (blocks = ['heading', 'card', 'card']) => `<div class="t7-stack12" aria-label="Đang tải">${blocks.map((b) => skeleton(SKEL[b][0], { radius: SKEL[b][1] })).join('')}</div>`;

/** InventoryEmpty: VEmptyState (media inbox, tiêu đề, mô tả) + (khe 16 + VButton secondary). InventoryDenied: media lock, "Bạn chưa có quyền …", nút "Về Kho". */
export const invEmpty = ({ title, desc, action = '', fill = true }) => emptyState({
  header: [emptyMedia('inbox'), emptyTitle(title), emptyDesc(desc)],
  content: action ? `${gap(16)}<div class="t7-empty__act">${button(action, { variant: 'secondary' })}</div>` : '', fill,
});
export const invDenied = (what, next) => emptyState({
  header: [emptyMedia('lock'), emptyTitle(`Bạn chưa có quyền ${what}`), emptyDesc(next)],
  content: `${gap(16)}<div class="t7-empty__act">${button('Về Kho', { variant: 'secondary' })}</div>`,
});
/** InventoryStale: VBanner warning + khe 8 + VButton secondary. InventoryLocked: VBanner info. */
export const invStale = (title, desc, action = 'Tải lại') => `<div class="t7-stack8 t7-start">${banner('warning', title, desc)}${button(action, { variant: 'secondary' })}</div>`;
export const invLocked = (title, desc) => banner('info', title, desc);

/** K7FilterChips: hàng VChip cuộn ngang khe 8; chip chọn tone primary; count → " n" (0 → textSecondary). */
export const filterChips = (items, selected) => `<div class="t7-chips">${items.map(([key, label, count]) => `<button type="button" class="t7-chip t7-chip--${key === selected ? 'primary' : 'neutral'}" aria-pressed="${key === selected}"><span>${esc(label)}</span>${count != null ? `<em class="${count === 0 ? 'is-zero' : ''}"> ${count}</em>` : ''}</button>`).join('')}</div>`;

/** VConfirmDialog (showDialog, mọi khổ): hộp 280–440 bo 16 nền surface, đệm 24 (web) / 20; tiêu đề H3 w700; khe 8; câu bodyDefault textSecondary; khe 24; nút canh phải khe 8: Hủy (secondary) | hành động (primary, danger khi destructive). */
export function confirmDialog({ title, message, cancel, action, destructive = false, wide = false }) {
  return `<div class="sh-scrim sh-scrim--dialog"><section class="t7-confirm${wide ? ' t7-confirm--web' : ''}" role="alertdialog" aria-modal="true" aria-label="${esc(title)}">
    <h2>${esc(title)}</h2><p>${esc(message)}</p>
    <div class="t7-confirm__acts">${button(cancel, { variant: 'secondary' })}${button(action, { tone: destructive ? 'danger' : '' })}</div></section></div>`;
}
