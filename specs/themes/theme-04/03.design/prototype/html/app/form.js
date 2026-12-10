// PR-04 Tạo / sửa giá riêng (+ sheet "Đến ngày", "Tự động ghi đè giá trùng?", "Rời khỏi màn hình?", "Lưu thay đổi?"),
// PR-05 Chọn khách hàng, PR-06 Chọn sản phẩm, PR-07 Chọn đơn vị bán.
// Nguồn Flutter (apps/erp/lib/features/pricing/):
//   presentation/pages/{pricing_form_page, pricing_pick_customer_page, pricing_pick_product_page, pricing_pick_unit_page}.dart
//   presentation/widgets/{price_rule_form_body, price_rule_form_edit_header, price_rule_form_readiness_summary, price_rule_price_field,
//     price_rule_warning_banner, price_rule_form_blocking_states, price_rule_overwrite_confirm_dialog, price_rule_leave_form_dialog,
//     price_rule_save_confirm_sheet, pricing_selectable_entity_card}.dart
//   logic/{price_rule_form_cubit, price_rule_form_state}.dart
// Mọi route /pricing/* nằm ngoài khung: web không thanh bên, app bar hết ngang, thân cột 720.
import {
  appBar, avatar, banner, icon, button, card, datePicker, esc, field, iconBox, moneyField, pickerField, radio,
  scaffold, searchBar, section, skeleton, textAreaCounter, textAreaPlain, toast,
} from './ds.js';
import { legacyEmpty } from './list.js';
import { CUSTOMERS, PRODUCTS, UNITS, dong, money } from './data.js';

// ---------------------------------------------------------------- hàm thuần (đối chiếu Dart)

/**
 * PriceRuleFormReadinessSummary._formatDiffWithPercent: dấu "+" chỉ khi dương; số tiền lấy trị tuyệt đối → chênh âm MẤT dấu trừ ở phần tiền,
 * chỉ phần % còn "-" (toStringAsFixed(1), "." → ","). base 0 → chỉ tiền.
 */
export function diffWithPercent(diff, base) {
  const label = `${diff > 0 ? '+' : ''}${money(Math.abs(diff))}`;
  if (base === 0) return label;
  const pct = (diff / base) * 100;
  return `${label} (${pct > 0 ? '+' : ''}${pct.toFixed(1).replace('.', ',')}%)`;
}

/** PriceRuleFormEditing.showReadinessSummary: có giá > 0 và (có giá hiện tại hoặc có giá sàn không ẩn). */
export const showSummary = (f) => f.price != null && f.price > 0 && (f.list != null || (!f.floorHidden && f.floor != null));
/** isBelowFloor. */
export const isBelowFloor = (f) => !f.floorHidden && f.floor != null && f.price != null && f.price < f.floor;
/** isValid: đủ khách, sản phẩm, đơn vị, giá > 0, từ ngày. */
export const isValid = (f) => !!(f.customer && f.product && f.unit && f.price > 0 && f.from);
/** Nút Lưu sáng: hợp lệ; sửa thì phải đã đổi gì đó; dữ liệu đã đổi (stale) thì phải "Tải lại" trước. Rà luồng 2026-12-06. */
export const canSave = (f) => isValid(f) && !f.submitting && !f.stale && (f.mode !== 'edit' || !!f.dirty);

/** _ComparisonRow: giá trị dài hơn 20 ký tự → nhãn và giá trị xếp 2 dòng (giá trị canh phải). */
export const isLongValue = (v) => v.length > 20;

// ---------------------------------------------------------------- trạng thái

// Rà luồng 2026-12-06: "Từ ngày" mặc định hôm nay (TH-04 US-02.4 FR-01; ngày mẫu 22/11/2026). Sửa: dirty = đã đổi gì chưa (Lưu mờ khi chưa sửa);
// stale = máy chủ báo STATE_CHANGED (F-07: thông báo + "Tải lại", giữ form).
const EMPTY = { mode: 'create', customer: '', product: '', unit: '', price: null, list: null, floor: null, floorHidden: true, from: '22/11/2026', to: '', note: '', conflict: false, conflictId: null, submitting: false };
const FILLED = { ...EMPTY, customer: 'Công ty TNHH Thú y An Phát', product: 'Amoxicillin 500mg', unit: 'Hộp', price: 105000, list: 115741, floor: 90741, floorHidden: false, from: '22/11/2026', note: 'Theo hợp đồng đại lý Q4' };
const EDIT = {
  ...FILLED, mode: 'edit', customerId: '7c9e6679-7425-40de-944b-e07fc1f90ae7', price: 105000, list: 115741, floor: 90741, from: '01/07/2026', note: 'Theo hợp đồng đại lý Q4',
  updatedBy: 'Nguyễn Thị Lan', updatedAt: '05/10/2026 · 10:21', dirty: false,
};

export function formState(state) {
  switch (state) {
    case 'new': return EMPTY;
    case 'customer-picked': return { ...EMPTY, customer: 'Công ty TNHH Thú y An Phát', product: 'Amoxicillin 500mg', list: 115741, from: '22/11/2026' };
    case 'filled': return FILLED;
    case 'price-only-list': return { ...FILLED, unit: '', floor: null, floorHidden: true, price: 105000 };
    case 'below-floor': return { ...FILLED, price: 85000 };
    case 'above-list': return { ...FILLED, price: 135000 };
    case 'conflict': return { ...FILLED, conflictId: 'r1' };
    case 'submitting': return { ...FILLED, submitting: true };
    case 'save-error': return FILLED;
    case 'note-long': return { ...FILLED, to: '31/12/2026', note: 'Áp dụng theo hợp đồng đại lý quý 4/2026, số HĐ 12/2026/AP-VET, giao hàng tại kho Thủ Đức.' };
    case 'edit': return EDIT;
    // Đổi ngày không tự bật lưu ý ghi đè (chỉ khi máy chủ báo trùng); lưu ý nằm ở hộp "Lưu thay đổi?" (rà luồng 2026-12-06).
    case 'edit-dates': return { ...EDIT, price: 99000, to: '31/12/2026', dirty: true };
    case 'edit-below': return { ...EDIT, price: 88000, dirty: true };
    case 'state-changed': return { ...EDIT, price: 99000, dirty: true, stale: true };
    default: return EMPTY;
  }
}

// ---------------------------------------------------------------- PR-04

/** Nút ← của form: VIconBox(arrowBack) 40 nền trong suốt trong ô leading 56 (màn chọn dùng ‹ chevronLeft của VAppBar). */
const backArrow = () => iconBox({ ic: 'arrowLeft', size: 40, iconSize: 20, cls: 't4-ibox--clear t4-backbox' });

/** PriceRuleFormReadinessSummary: VCard nền successBg viền success, đệm 16; hàng: nhãn bodySmall textPrimary | giá trị monoNumeric; mỗi hàng đệm dưới 8. */
export function summaryCard(f) {
  const floor = f.floorHidden ? null : f.floor;
  const rows = [];
  if (f.list != null) rows.push(['Giá hiện tại', money(f.list), '']);
  if (floor != null) rows.push(['Giá sàn', money(floor), '']);
  // Rà luồng 2026-12-06: chênh lệch có dấu đủ (signedDiff); so với giá hiện tại chữ thường, chỉ dưới sàn mới đỏ (như iPhone).
  if (f.price != null && f.list != null) rows.push(['So với giá hiện tại', signedDiff(f.price - f.list, f.list), '']);
  if (f.price != null && floor != null) rows.push(['So với giá sàn', signedDiff(f.price - floor, floor), f.price < floor ? 'danger' : 'success']);
  return `<div class="t4-summary">${rows.map(([l, v, tone]) => `<div class="t4-cmp${isLongValue(v) ? ' is-long' : ''}"><span>${esc(l)}</span><b class="${tone ? `is-${tone}` : ''}">${esc(v)}</b></div>`).join('')}</div>`;
}

/** PriceRuleFormIdentityCard (sửa): VCard đệm 12; avatar 40 (chữ 16) + tên w600 (bỏ dòng mã khách UUID, rà luồng 2026-12-06); khe 16; "Sản phẩm" | giá trị, khe 8 (+4), "Đơn vị bán" | giá trị. */
export function identityCard(f) {
  return card(`<div class="t4-idcard">
    <div class="t4-idcard__head">${avatar(f.customer).replace('font-size:14px', 'font-size:16px')}<div><b>${esc(f.customer)}</b></div></div>
    <div class="t4-kv"><span>Sản phẩm</span><b>${esc(f.product)}</b></div>
    <div class="t4-kv"><span>Đơn vị bán</span><b>${esc(f.unit)}</b></div>
  </div>`, { pad: false, cls: 't4-idcard-wrap' });
}

/** PriceRuleFormLastUpdatedCard: VCard nền surfaceAlt đệm 12; VIconBox info 36 (nền surface) + "Cập nhật gần nhất" w700 / "Cập nhật bởi: …" / thời gian bodySmallMono. */
export function lastUpdatedCard(f) {
  return card(`<div class="t4-lastupd">${iconBox({ ic: 'info', size: 36, iconSize: 18, cls: 't4-ibox--muted' })}<div><b>Cập nhật gần nhất</b><span>Cập nhật bởi: ${esc(f.updatedBy)}</span><span class="t4-mono">${esc(f.updatedAt)}</span></div></div>`, { pad: false, cls: 't4-lastupd-wrap' });
}

/** _FormWarnings: dưới sàn (VBanner warning) rồi ghi đè (VBanner info + "Xem giá riêng hiện có >" labelSmall primary); khe 16 giữa và sau. */
/** Câu F-07 (TH-04 US-02.8 FR-04). */
export const STALE_TITLE = 'Dữ liệu đã thay đổi';
export const STALE_DESC = 'Giá riêng này vừa được cập nhật bởi người khác. Tải lại để xem phiên bản mới nhất.';

export function warnings(f) {
  const out = [];
  if (f.stale) out.push(banner('warning', STALE_TITLE, STALE_DESC, { footer: '<button type="button" class="t4-bannerlink">Tải lại</button>' }));
  if (isBelowFloor(f)) out.push(banner('warning', 'Giá riêng thấp hơn giá sàn', 'Bạn vẫn có thể lưu nếu có quyền ghi đè giá sàn.'));
  if (f.conflict || f.conflictId) {
    const link = f.conflictId ? '<button type="button" class="t4-bannerlink">Xem giá riêng hiện có &gt;</button>' : '';
    out.push(banner('info', 'Lưu ý tự động ghi đè giá trùng', 'Khoảng thời gian hiệu lực mới bị trùng với giá riêng đang áp dụng khác. Khi lưu, hệ thống sẽ tự động ghi đè giá riêng cũ.', { footer: link }));
  }
  return out.length ? `<div class="t4-warnings">${out.join('')}</div>` : '';
}

// ---------------------------------------------------------------- PR-04 iPhone (thiết kế lại, chốt qua Impeccable Live 2026-12-04)
// Phương án "gọn, giá nổi bật" (CSS .t4mfm-*): ← + tiêu đề; khối chọn Khách hàng / Sản phẩm & đơn vị (nhãn nhỏ + giá trị, ›; một ô mở sheet gộp);
// khối giá: ô số mono 28 + "đ", dưới là Giá hiện tại | Giá sàn và hai dòng chênh lệch; Từ ngày | Đến ngày cạnh nhau; Ghi chú; chân "Hủy | Lưu".
// Web (form-web.js) không đổi. Lệch Flutter cũ (sửa khi làm Flutter):
//  - cảnh báo dưới sàn nằm trong khối giá (viền đỏ + câu), không còn banner vàng đầu form; ghi đè giá trùng nằm ngay trên ô ngày;
//  - chênh lệch có dấu đủ ("−10.741đ (−9,3%)"); so với giá hiện tại chữ xám (thấp hơn giá niêm yết là bình thường), chỉ dưới sàn mới đỏ;
//  - ô tiền dùng dấu chấm "105.000" như mọi chỗ khác; sửa: khối khách / SP / ĐV chỉ đọc, không hiện mã UUID;
//  - "Cập nhật gần nhất" thành một dòng chữ xám cuối form.

/** Chênh lệch có dấu đủ cho iPhone: "−10.741đ (−9,3%)", "+14.259đ (+15,7%)"; base 0 → chỉ tiền. */
export function signedDiff(diff, base) {
  const sign = diff > 0 ? '+' : diff < 0 ? '−' : '';
  const label = `${sign}${money(Math.abs(diff))}`;
  if (!base) return label;
  const pct = Math.abs((diff / base) * 100).toFixed(1).replace('.', ',');
  return `${label} (${sign}${pct}%)`;
}

const dotted = (n) => String(n).replace(/\B(?=(\d{3})+(?!\d))/g, '.');

function pickLine(label, value, hint, { disabled = false, readonly = false } = {}) {
  const tag = readonly ? 'div' : 'button';
  return `<${tag}${readonly ? '' : ' type="button"'} class="t4mfm-line${readonly ? ' is-readonly' : ''}"${disabled ? ' disabled' : ''}><small>${esc(label)}${readonly ? '' : ' *'}</small><span class="${value ? 'has-value' : ''}">${esc(value || hint)}</span>${readonly ? '' : icon('chevronRight')}</${tag}>`;
}

function priceBlock(f) {
  const floor = f.floorHidden ? null : f.floor;
  const below = isBelowFloor(f);
  const cmp = (label, val) => `<span>${label}<b>${val != null ? money(val) : '—'}</b></span>`;
  const diffs = [];
  if (f.price > 0 && f.list != null) diffs.push(`<div class="t4mfm-diff"><span>So với giá hiện tại</span><b>${esc(signedDiff(f.price - f.list, f.list))}</b></div>`);
  if (f.price > 0 && floor != null) diffs.push(`<div class="t4mfm-diff${below ? ' is-danger' : ' is-ok'}"><span>So với giá sàn</span><b>${esc(signedDiff(f.price - floor, floor))}</b></div>`);
  const warn = below ? `<p class="t4mfm-warn">${icon('alert')}<span><b>Thấp hơn giá sàn.</b> Bạn vẫn có thể lưu nếu có quyền ghi đè giá sàn.</span></p>` : '';
  return `<div class="t4mfm-price${below ? ' is-below' : ''}"><small>Giá riêng cho khách *</small>
    <label><input inputmode="numeric" value="${f.price != null ? dotted(f.price) : ''}" placeholder="0" aria-label="Giá riêng cho khách"><span>đ</span></label>
    <div class="t4mfm-cmp">${cmp('Giá hiện tại', f.list)}${cmp('Giá sàn', floor)}</div>${diffs.join('')}${warn}</div>`;
}

function conflictNote(f) {
  if (!(f.conflict || f.conflictId)) return '';
  const link = f.conflictId ? '<button type="button" class="t4mfm-link">Xem giá riêng hiện có</button>' : '';
  return `<div class="t4mfm-note-info">${icon('info')}<div><b>Lưu ý tự động ghi đè giá trùng</b><span>Thời gian hiệu lực trùng với giá riêng đang áp dụng khác. Khi lưu, giá riêng cũ sẽ bị ghi đè.</span>${link}</div></div>`;
}

function formBody(f) {
  const edit = f.mode === 'edit';
  const stale = f.stale ? `<div class="t4mfm-note-info is-warn">${icon('alert')}<div><b>${STALE_TITLE}</b><span>${STALE_DESC}</span><button type="button" class="t4mfm-link">Tải lại</button></div></div>` : '';
  // Một ô "Sản phẩm & đơn vị" (mở sheet gộp PR-06 + PR-07): "Amoxicillin 500mg · Hộp"; có SP chưa có ĐV → "… · chưa chọn đơn vị".
  const pu = f.product ? `${f.product} · ${f.unit || 'chưa chọn đơn vị'}` : '';
  const box = edit
    ? `${pickLine('Khách hàng', f.customer, '', { readonly: true })}${pickLine('Sản phẩm & đơn vị', pu, '', { readonly: true })}`
    : `${pickLine('Khách hàng', f.customer, 'Chọn khách hàng')}${pickLine('Sản phẩm & đơn vị', pu, 'Chọn sản phẩm và đơn vị bán')}`;
  const date = (label, value, hint) => `<button type="button" class="t4mfm-date"><small>${label}</small><span class="${value ? 'has-value' : ''}">${icon('calendar')}${esc(value || hint)}</span></button>`;
  const noteLen = [...(f.note || '')].length;
  return `<div class="t4mfm-scroll">
    ${stale}<div class="t4mfm-box">${box}</div>
    ${priceBlock(f)}
    ${conflictNote(f)}
    <div class="t4mfm-dates">${date('Từ ngày *', f.from, 'Chọn ngày')}${date('Đến ngày', f.to, 'Không giới hạn')}</div>
    <label class="t4mfm-notefield"><small>Ghi chú</small><textarea rows="${noteLen > 60 ? 3 : 2}" placeholder="Không bắt buộc">${esc(f.note)}</textarea><span>${noteLen}/500</span></label>
    ${edit ? `<p class="t4mfm-upd">Cập nhật gần nhất bởi ${esc(f.updatedBy)} · <span>${esc(f.updatedAt)}</span></p>` : ''}
  </div>`;
}

export function formPage(f, v, { toastHtml = '' } = {}) { // eslint-disable-line no-unused-vars
  const edit = f.mode === 'edit';
  return `<div class="t4-page t4mfm">
    <header class="t4mfm-bar"><button type="button" class="t4mfm-back" aria-label="Quay lại">${icon('arrowLeft')}</button><h1>${edit ? 'Sửa giá riêng' : 'Tạo giá riêng'}</h1></header>
    ${formBody(f)}
    <footer class="t4mfm-foot">${button('Hủy', { variant: 'secondary', disabled: f.submitting })}${button(f.submitting ? 'Đang lưu...' : 'Lưu', { disabled: !canSave(f) })}</footer>
    ${toastHtml}
  </div>`;
}

/** F-08: PriceRuleFormNoPermissionState (VEmptyState tone primary, khoá) — nút ‹ mặc định của VAppBar. */
export function formNoPermission(v, edit) {
  return scaffold({
    appbar: appBar(edit ? 'Sửa giá riêng' : 'Tạo giá riêng', { back: true }),
    body: legacyEmpty({ ic: 'lock', tone: 'primary', title: edit ? 'Bạn không có quyền sửa giá riêng' : 'Bạn không có quyền tạo giá riêng', desc: edit ? 'Liên hệ quản trị viên nếu bạn cần quyền chỉnh sửa giá riêng.' : 'Liên hệ quản trị viên nếu bạn cần quyền tạo giá riêng.', action: 'Đóng' }),
    placeWidth: v.width, windowWidth: v.width,
  });
}

/** F-07 (rà luồng 2026-12-06): giữ form đang sửa, thêm thông báo "Dữ liệu đã thay đổi" + "Tải lại" ở đầu; Lưu mờ tới khi tải lại. */
export function formStateChanged(v) {
  return formPage(formState('state-changed'), v);
}

// ---------------------------------------------------------------- sheet của form (showVBottomSheet)

/** _pickEffectiveTo: không tiêu đề sheet; đệm 16/8/16/16: "Đến ngày" H4 canh giữa, khe 16, "Chọn ngày cụ thể" (secondary), khe 8, "Không giới hạn" (primary). */
export const effectiveToSheet = () => `<div class="t4-sheetpad t4-sheetpad--top8">
  <p class="t4-h4 t4-center">Đến ngày</p><i class="t4-gap" style="height:16px"></i>
  ${button('Chọn ngày cụ thể', { variant: 'secondary', full: true })}<i class="t4-gap" style="height:8px"></i>${button('Không giới hạn', { full: true })}
</div>`;

/** Hàng tiêu đề tự vẽ trong sheet: H3 w700 + nút × 20 textSecondary (InkWell đệm 4 → vùng chạm 28). */
const sheetTitleRow = (title) => `<div class="t4-sheethead"><h2>${esc(title)}</h2><button type="button" class="t4-xbtn" aria-label="Đóng">${icon('close')}</button></div>`;

/** showPriceRuleOverwriteConfirmDialog: tên "Dialog" nhưng là bottom sheet, không tiêu đề sheet; tự vẽ hàng tiêu đề + ×. */
export const overwriteSheet = () => `<div class="t4-sheetpad t4-sheetpad--top8">
  ${sheetTitleRow('Tự động ghi đè giá trùng?')}<i class="t4-gap" style="height:4px"></i>
  <p class="t4-body2">Bạn có chắc muốn tự động ghi đè giá riêng này?</p><i class="t4-gap" style="height:16px"></i>
  ${banner('info', 'Lưu ý tự động ghi đè', 'Tạo giá riêng này sẽ tự động ghi đè giá riêng đang áp dụng trùng khoảng thời gian (nếu có).')}
  <i class="t4-gap" style="height:24px"></i>
  <div class="t4-row2">${button('Hủy', { variant: 'secondary', full: true })}${button('Ghi đè & Lưu', { full: true })}</div>
</div>`;

/** showPriceRuleLeaveFormDialog: sheet có tiêu đề "Rời khỏi màn hình?" + gạch; đệm 16/12/16/16; câu xám; khe 24; "Ở lại chỉnh sửa" | khe 12 | "Rời khỏi" (đỏ). */
export const leaveSheet = () => `<div class="t4-sheetpad t4-sheetpad--top12">
  <p class="t4-body2">Những thay đổi chưa lưu sẽ bị mất.</p><i class="t4-gap" style="height:24px"></i>
  <div class="t4-row2 t4-row2--12">${button('Ở lại chỉnh sửa', { variant: 'secondary', full: true })}${button('Rời khỏi', { tone: 'danger', full: true })}</div>
</div>`;

/**
 * PriceRuleSaveConfirmSheet: không tiêu đề sheet; hàng tiêu đề tự vẽ + câu xám; VCard đệm 16 các hàng "Nhãn:" | cũ → mới (mũi tên + giá trị mới xanh w600);
 * hàng "Từ ngày:" chỉ khi đổi; "Đến ngày:" luôn có (kể cả không đổi: "Không giới hạn → Không giới hạn"). Đổi ngày → VBanner info.
 * Ô lý do (VTextArea 3 dòng) + bộ đếm tự vẽ "n/200" caption muted; "Hủy" | "Lưu thay đổi".
 */
export function saveConfirmSheet({ oldPrice, newPrice, oldTo, newTo, reason = '' }) {
  const row = (l, a, b) => `<div class="t4-chg"><span>${esc(l)}</span><span class="t4-chg__val"><span>${esc(a)}</span><b>→</b><b>${esc(b)}</b></span></div>`;
  const dateChanged = oldTo !== newTo;
  return `<div class="t4-sheetpad t4-sheetpad--top8">
    ${sheetTitleRow('Lưu thay đổi?')}<i class="t4-gap" style="height:4px"></i>
    <p class="t4-body2">Bạn có chắc muốn cập nhật giá riêng này?</p><i class="t4-gap" style="height:16px"></i>
    ${card(`<div class="t4-stack8">${row('Giá riêng:', oldPrice, newPrice)}${row('Đến ngày:', oldTo, newTo)}</div>`)}
    ${dateChanged ? `<i class="t4-gap" style="height:16px"></i>${banner('info', 'Lưu ý tự động ghi đè', 'Cập nhật thời gian hiệu lực này sẽ tự động ghi đè giá riêng đang áp dụng trùng khoảng thời gian (nếu có).')}` : ''}
    <i class="t4-gap" style="height:16px"></i>
    ${field({ label: 'Lý do thay đổi (không bắt buộc)', control: textAreaPlain({ value: reason, hint: 'Nhập lý do thay đổi...', lines: 3 }) })}
    <i class="t4-gap" style="height:4px"></i><p class="t4-count">${reason.length}/200</p>
    <i class="t4-gap" style="height:24px"></i>
    <div class="t4-row2">${button('Hủy', { variant: 'secondary', full: true })}${button('Lưu thay đổi', { full: true })}</div>
  </div>`;
}

/**
 * VToast lỗi khi lưu (chỉ hiện message). bottomBar của VPageScaffold là bottomNavigationBar → SnackBar nổi NGAY TRÊN hàng "Hủy | Lưu"
 * (thanh cao 1 + 16 + 44 + 16 = 77, iPhone thêm 34 vùng an toàn).
 */
/** Toast lỗi lưu nổi ngay trên chân "Hủy | Lưu" của form iPhone (chân cao 69 + vùng Home 34). */
export const saveErrorToast = (v) => toast('danger', 'Lỗi', 'Không thể lưu giá riêng. Vui lòng thử lại.', { bottom: 12 + 69 + (v.device === 'iphone' ? 34 : 0) });

// ---------------------------------------------------------------- PR-05 / 06 / 07

const pickError = (msg) => legacyEmpty({ ic: 'error', title: 'Đã xảy ra lỗi', desc: msg, action: 'Thử lại' });

/** Khung sheet chọn iPhone dùng chung PR-05 / PR-06 (chốt 2026-12-04): sheet 88% đè lên form, tiêu đề + ×, ô tìm tự focus, danh sách hàng phẳng. */
function pickSheet({ title, sub = '', hint, query = '', body }) {
  return `<div class="sh-scrim sh-scrim--sheet t4-m3scrim"><section class="t4-sheet t4mk" role="dialog" aria-modal="true" aria-label="${esc(title)}"><div class="sh-sheet__handle" aria-hidden="true"></div>
    <header class="t4mk-head"><div class="t4mk-titles"><h2>${esc(title)}</h2>${sub ? `<p>${esc(sub)}</p>` : ''}</div><button type="button" class="t4mk-x" aria-label="Đóng">${icon('close')}</button></header>
    <div class="t4mk-search">${searchBar({ value: query, hint, clear: !!query, focused: true })}</div>
    <div class="t4mk-scroll">${body}</div>
  </section></div>`;
}

const pickSkelRows = (n = 5) => `<ul class="t4mk-list">${`<li class="t4mk-row" aria-hidden="true">${skeleton(40, { w: '40px', radius: 20 })}<span class="t4mk-main">${skeleton(14, { w: '180px', radius: 4 })}<i class="t4-gap" style="height:6px"></i>${skeleton(12, { w: '110px', radius: 4 })}</span></li>`.repeat(n)}</ul>`;

/**
 * PR-05 Chọn khách hàng — iPhone (thiết kế lại, chốt qua Impeccable Live 2026-12-04; web dùng pick-web.js, không đổi).
 * Sheet cao 88% đè lên form (form mờ phía sau): tay nắm, "Chọn khách hàng" + ×, ô tìm tự focus, danh sách hàng phẳng (chữ tắt tròn 40,
 * tên, SĐT / email, KH & NCC → "· Cũng là NCC"); chạm là chọn và đóng sheet — không có nút "Chọn"; đang chọn nền xanh nhạt + ✓. CSS .t4mk-*.
 */
export function customerPickSheet(state) {
  const sel = state === 'selected' ? 'c1' : null;
  const query = state === 'empty' ? 'hoàng long' : '';
  const row = (c) => {
    const on = c.id === sel;
    return `<li><button type="button" class="t4mk-row${on ? ' is-sel' : ''}" aria-pressed="${on}">${avatar(c.name)}<span class="t4mk-main"><b>${esc(c.name)}</b><span>${esc(c.sub)}${c.role === 'KH & NCC' ? ' · Cũng là NCC' : ''}</span></span>${on ? icon('check', 't4mk-ck') : ''}</button></li>`;
  };
  let body;
  if (state === 'loading') body = pickSkelRows();
  else if (state === 'error') body = pickError('Không tải được danh sách khách hàng.');
  else if (state === 'empty') body = legacyEmpty({ ic: 'user', title: 'Không tìm thấy khách hàng', desc: 'Thử từ khóa khác hoặc kiểm tra chính tả.' });
  else body = `<ul class="t4mk-list">${CUSTOMERS.map(row).join('')}</ul>`;
  return pickSheet({ title: 'Chọn khách hàng', hint: 'Tìm tên hoặc số điện thoại', query, body });
}

/** Form nền khi mở sheet chọn khách: ca "Đã chọn" mở lại sheet sau khi đã chọn An Phát. */
export const customerPickBackground = (state) => (state === 'selected' ? { ...EMPTY, customer: 'Công ty TNHH Thú y An Phát' } : EMPTY);

/**
 * PR-06 + PR-07 Chọn sản phẩm & đơn vị — iPhone (thiết kế lại, chốt qua Impeccable Live 2026-12-04; web dùng pick-web.js, không đổi).
 * Một sheet thay hai màn chọn: cùng khung .t4mk-* với PR-05; tiêu đề "Chọn sản phẩm & đơn vị" + câu "Chạm một dòng để chọn cả sản phẩm
 * và đơn vị"; danh sách gộp nhóm theo sản phẩm (đầu nhóm: ô hộp 28, tên, "n đơn vị"), mỗi dòng là một đơn vị bán: tên + nhãn "Cơ bản",
 * giá sàn (ẩn → bỏ dòng; thiếu → "Không có giá sàn") | giá mono + "giá hiện tại" (trước VAT; thiếu → "Chưa có giá"); chạm là chọn cả hai và đóng.
 * Sản phẩm chưa có đơn vị: "Chưa có đơn vị bán — không chọn được". Form iPhone chỉ còn một ô "Sản phẩm & đơn vị" mở sheet này.
 * Cần khi làm Flutter: tải danh sách sản phẩm kèm đơn vị bán + giá (hiện là hai RPC riêng). CSS .t4mk-* + .t4mp-* + .t4mu-*.
 */
const UNITS_OF = (p) => (p.id === 'sp1' ? UNITS : p.baseUnit ? [{ id: `${p.id}-base`, name: p.baseUnit, base: true, list: p.listBeforeVat, floor: null, floorHidden: false }] : []);

export function productUnitPickSheet(state) {
  const sel = state === 'selected' ? 'u1' : null;
  const query = state === 'empty' ? 'xyz' : '';
  const urow = (u) => {
    const on = u.id === sel;
    // Giá sàn ẩn (không có quyền xem) → không có dòng; thiếu giá sàn → "Không có giá sàn".
    const floor = u.floorHidden ? '' : u.floor != null ? `Giá sàn ${dong(u.floor)}` : 'Không có giá sàn';
    const side = u.list != null ? `<b>${dong(u.list)}</b><small>giá hiện tại</small>` : '<small>Chưa có giá</small>';
    return `<li><button type="button" class="t4mk-row t4mu-row${on ? ' is-sel' : ''}" aria-pressed="${on}"><span class="t4mk-main"><b>${esc(u.name)}${u.base ? '<i class="t4mu-base">Cơ bản</i>' : ''}</b>${floor ? `<span>${floor}</span>` : ''}</span><span class="t4mp-side">${side}</span>${on ? icon('check', 't4mk-ck') : ''}</button></li>`;
  };
  const group = (p) => {
    const units = UNITS_OF(p);
    return `<li class="t4mu-grp"><p class="t4mu-gh"><span class="t4mp-box">${icon('package')}</span><b>${esc(p.name)}</b><span>${units.length ? `${units.length} đơn vị` : ''}</span></p>${units.length ? `<ul>${units.map(urow).join('')}</ul>` : '<p class="t4mu-none">Chưa có đơn vị bán — không chọn được</p>'}</li>`;
  };
  let body;
  if (state === 'loading') body = pickSkelRows();
  else if (state === 'error') body = pickError('Không tải được danh sách sản phẩm.');
  else if (state === 'empty') body = legacyEmpty({ ic: 'inventory', title: 'Không tìm thấy sản phẩm', desc: 'Thử từ khóa khác hoặc kiểm tra chính tả.' });
  else body = `<ul class="t4mk-list t4mu-groups">${PRODUCTS.map(group).join('')}</ul>`;
  return pickSheet({ title: 'Chọn sản phẩm & đơn vị', sub: 'Chạm một dòng để chọn cả sản phẩm và đơn vị', hint: 'Tìm tên sản phẩm', query, body });
}

/** Form nền khi mở sheet sản phẩm & đơn vị: đã chọn khách; ca "Đã chọn" mở lại sau khi đã chọn Amoxicillin · Hộp. */
export const productUnitPickBackground = (state) => ({
  ...EMPTY, customer: 'Công ty TNHH Thú y An Phát',
  ...(state === 'selected' ? { product: 'Amoxicillin 500mg', unit: 'Hộp', list: 115741, floor: 90741, floorHidden: false } : {}),
});

/** _priceSubtitle: "Giá hiện tại: X • Giá sàn: Y"; thiếu giá hiện tại → "--"; sàn ẩn / thiếu → bỏ phần sàn; thiếu cả hai → không có dòng. */
export function unitSubtitle(u) {
  const showFloor = !u.floorHidden && u.floor != null;
  if (u.list == null && !showFloor) return '';
  return `Giá hiện tại: <i class="t4-mono">${u.list == null ? '--' : dong(u.list)}</i>${showFloor ? ` • Giá sàn: <i class="t4-mono">${dong(u.floor)}</i>` : ''}`;
}


