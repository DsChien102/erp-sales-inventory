// SG-03 Chọn đơn vị bán, SG-04 Chọn / tạo nhanh khách, SG-05 Điều chỉnh giá — đều là sheet đáy mở trên SG-02.
// Nguồn Dart (apps/erp/lib/features/sales/presentation/widgets/):
//   sales_product_unit_sheet.dart (SG-03);
//   sales_customer_select_sheet.dart, sales_customer_picker_{body, card, loading_state, search_bar, body_empty_state, body_no_result_state,
//   body_error_state}.dart, sales_customer_quick_create_sheet.dart (SG-04); bloc/shared/sales_customer_picker_cubit.dart (câu lỗi);
//   sales_compose_price_adjust_sheet.dart (SG-05).
import {
  banner, button, emptyDesc, emptyMedia, emptyState, emptyTitle, esc, field, fieldLabel, gap, icon, iconBox, input,
  keypadSheet, radio, searchBar, skeleton, textArea,
} from './ds.js';
import { CUSTOMERS, PRODUCTS, customerSubtitle, money } from './data.js';

// ---------------------------------------------------------------- SG-03

/** Dòng phụ đơn vị: "<giá> · Tồn <N>" (thiếu tồn → chỉ giá). */
export const unitSubtitle = (u) => (u.stock == null ? money(u.price) : `${money(u.price)} · Tồn ${u.stock}`);

/**
 * SalesProductUnitSheet: showVBottomSheet, nội dung SizedBox cao = 1/3 chiều cao màn (844 → 281; 800 → 267), không theo số đơn vị.
 * VPagePadding: "Chọn đơn vị bán" H4 w700; khe 16; danh sách thẻ (khe 8) cuộn trong phần còn lại; khe 16; "Hủy" | "Xác nhận"; khe 8.
 * Thẻ: VCard đệm 16 (chọn → tone primary: nền surfaceBrand, viền borderBrand); ô icon 36 (hộp 20, bo 12; chọn → nền successBgPressed + textBrand,
 * chưa → surfaceAlt + textSecondary); khe 8; tên bodyDefault w700, khe 4, "giá · Tồn N" bodySmall; khe 8; radio bên phải. Không có tên sản phẩm trên sheet.
 */
export function unitSheet(selectedIdx = 0, product = PRODUCTS[3]) {
  const cards = product.units.map((u, i) => {
    const on = i === selectedIdx;
    return `<div class="t5-card t5-card--pad t5-ucard${on ? ' is-tone-primary' : ''}">${iconBox({ ic: 'inventory', size: 36, iconSize: 20, radius: 12, cls: on ? 't5-ibox--selbrand' : 't5-ibox--alt' })}
      <span class="t5-ucard__t"><b>${esc(u.name)}</b>${gap(4)}<span>${esc(unitSubtitle(u))}</span></span>${radio(on)}</div>`;
  }).join(gap(8));
  return `<div class="t5-fixsheet"><h2 class="t5-h4b">Chọn đơn vị bán</h2>${gap(16)}<div class="t5-fixsheet__list">${cards}</div>${gap(16)}
    <div class="t5-row2 t5-row2--8">${button('Hủy', { variant: 'secondary', full: true })}${button('Xác nhận', { full: true })}</div>${gap(8)}</div>`;
}
export const unitSheetHeight = (v) => v.height / 3;

// ---------------------------------------------------------------- SG-04

/** Chữ cái đầu: bỏ tiền tố loại hình ("Công ty TNHH", "Đại lý"…), lấy tên đầu + tên cuối ("Nguyễn Văn Hùng" → "NH"). */
export function initials(name) {
  const w = name.replace(/^(Công ty TNHH|Công ty CP|Công ty|Đại lý|Phòng khám)\s+/i, '').trim().split(/\s+/);
  // Rà luồng 2026-12-06: chữ đầu = tên đầu + tên cuối như mọi màn (Nguyễn Văn Hùng → "NH", trước "VH").
  return (w.length > 1 ? w[0][0] + w[w.length - 1][0] : w[0][0]).toUpperCase();
}

/**
 * Hàng khách iPhone (chốt Impeccable Live 2026-12-04, "nhóm có chữ cái đầu"): ô tròn 36 nền xanh nhạt chữ cái đầu (Khách lẻ: icon người, viền xanh nhạt);
 * tên 15 w600 1 dòng + phụ 12; đang chọn → nền xanh nhạt + ✓ xanh (thay radio); ngừng hoạt động → mờ 50%, không chạm được.
 */
export function customerCard({ title, sub, selected = false, disabled = false, walkIn = false }) {
  return `<button type="button" class="t5cp-row${selected ? ' is-on' : ''}${disabled ? ' is-off' : ''}"${disabled ? ' disabled' : ''}><span class="t5cp-av${walkIn ? ' is-walk' : ''}">${walkIn ? icon('user') : esc(initials(title))}</span>
    <span class="t5cp-t"><b>${esc(title)}</b><span>${esc(sub)}</span></span>${selected && !disabled ? `<i class="t5cp-check">${icon('check')}</i>` : ''}</button>`;
}

function pickerBody(state) {
  if (state === 'loading') {
    return `<p class="t5cp-count">${skeleton(16, { w: '120px', radius: 4 })}</p><div class="t5cp-grp">${Array.from({ length: 5 }, () => `<div class="t5cp-row t5cp-row--sk">${skeleton(36, { w: '36px', radius: 999 })}<span class="t5cp-t">${skeleton(14, { w: '160px', radius: 4 })}${skeleton(12, { w: '200px', radius: 4 })}</span></div>`).join('')}</div>`;
  }
  if (state === 'empty') return emptyState({ header: [emptyMedia('users'), emptyTitle('Chưa có khách hàng'), emptyDesc('Tiếp tục với Khách lẻ hoặc tạo nhanh.')] });
  if (state === 'no-result') return emptyState({ header: [emptyMedia('search'), emptyTitle('Không tìm thấy khách hàng'), emptyDesc('Không có kết quả cho “xyz”.')] });
  if (state === 'error') return emptyState({ header: [emptyMedia('alert'), emptyTitle('Không thể tải khách hàng'), emptyDesc('Kiểm tra kết nối và thử lại.')], content: `${gap(4)}${button('Thử lại', { variant: 'tertiary', tone: 'danger', cls: 't5-btn--fg-danger' })}`, tone: 'danger' }); // rà luồng 2026-12-06: có "Thử lại"
  const items = state === 'search' ? CUSTOMERS.filter((c) => /an|hùng/i.test(c.name)).slice(0, 2) : CUSTOMERS;
  const count = state === 'search' ? `${items.length} kết quả · “an”` : `${items.length} khách hàng`;
  const sel = state === 'selected' ? 'c2' : null;
  return `<p class="t5cp-count">${esc(count)}</p><div class="t5cp-grp">${items.map((c) => customerCard({ title: c.name, sub: customerSubtitle(c), selected: sel === c.id, disabled: !!c.inactive })).join('')}</div>`;
}

/**
 * showSalesCustomerSelectSheet iPhone (chốt Impeccable Live 2026-12-04): nội dung cao 72% màn (844 → 608).
 * Đầu: "Chọn khách hàng" 18 w700 | nút chữ xanh "+ Tạo nhanh" (thay nút "Tạo nhanh khách hàng" ở đáy); ô tìm nền xám 40 "Tìm tên, SĐT hoặc mã KH".
 * Vùng cuộn: nhóm "Khách lẻ / Không phát sinh công nợ" (bo 12, viền nhạt), "n khách hàng", nhóm danh sách khách (kẻ mảnh lề 62).
 * Chạm hàng là chọn và đóng ngay (không có nút "Chọn").
 */
export function customerSheet(state = 'loaded') {
  const walkInSelected = state !== 'selected';
  const q = { search: 'an', 'no-result': 'xyz' }[state] || '';
  return `<div class="t5cp"><div class="t5cp-head"><h2>Chọn khách hàng</h2><button type="button" class="t5cp-new">${icon('userPlus')}<span>Tạo nhanh</span></button></div>
    <div class="t5cp-tools">${searchBar({ value: q, hint: 'Tìm tên, SĐT hoặc mã KH', clear: !!q })}</div>
    <div class="t5cp-scroll"><div class="t5cp-grp">${customerCard({ title: 'Khách lẻ', sub: 'Không phát sinh công nợ', selected: walkInSelected, walkIn: true })}</div>
    ${pickerBody(state)}</div></div>`;
}
export const customerSheetHeight = (v) => v.height * 0.72;

/**
 * Tạo nhanh khách hàng iPhone (chốt Impeccable Live 2026-12-04, "chỉ hiện phần bắt buộc"): co theo nội dung.
 * Đầu: "Tạo nhanh khách hàng" 18 w700 + nút × 44; câu dẫn xám "Chỉ nhập thông tin cần thiết để tiếp tục bán hàng.".
 * Thân (khe 14): thanh phân đoạn iOS "Cá nhân" | "Tổ chức" (thay radio); "Tên khách hàng *"; "Số điện thoại *";
 * hàng gập viền đứt "+ Mã số thuế, địa chỉ · Không bắt buộc ˅" — mở (ca Tổ chức đã có dữ liệu) thì chevron xoay, hiện "Mã số thuế" + "Địa chỉ" 3 dòng.
 * [banner lỗi]; nút "Tạo & chọn khách hàng" cao 48 trên đường kẻ đáy.
 */
export function quickCreateSheet(state = 'empty') {
  const org = state === 'org';
  const filled = state === 'filled' || state === 'submitting' || state === 'error' || state === 'duplicate';
  const invalid = state === 'invalid';
  const name = org ? 'Công ty TNHH Thú y Hoà Bình' : filled ? 'Phạm Minh Tuấn' : '';
  // Trùng SĐT: ô SĐT là số đang trùng (rà luồng 2026-12-06 — trước ghi 0978… mà báo 0912… trùng).
  const phone = state === 'duplicate' ? '0912345678' : filled ? '0978123456' : org ? '0283 999 1234' : '';
  const tax = org ? '0315678901' : '';
  const moreOpen = org;
  const nameCtl = field({ label: 'Tên khách hàng', required: true, control: input({ value: name, hint: org ? 'Ví dụ: Công ty Minh Phát' : 'Ví dụ: Nguyễn Văn Bình', invalid }), error: invalid ? 'Vui lòng nhập tên khách hàng' : null });
  const phoneCtl = field({ label: 'Số điện thoại', required: true, control: input({ value: phone, hint: 'Ví dụ: 0988123456', invalid }), error: invalid ? 'Vui lòng nhập số điện thoại' : null });
  const seg = ['Cá nhân', 'Tổ chức'].map((t, i) => `<button type="button" role="radio" class="${(i === 1) === org ? 'is-on' : ''}" aria-checked="${(i === 1) === org}">${t}</button>`).join('');
  const more = `<button type="button" class="t5qm-more${moreOpen ? ' is-open' : ''}" aria-expanded="${moreOpen}">${icon('plus')}<span>Mã số thuế, địa chỉ</span><em>Không bắt buộc</em>${icon('chevronDown')}</button>`;
  const extra = moreOpen ? `<div class="t5-field">${fieldLabel('Mã số thuế')}${input({ value: tax, hint: 'Ví dụ: 0101234567' })}</div>
    <div class="t5-field">${fieldLabel('Địa chỉ')}${textArea({ value: '25 Nguyễn Thị Minh Khai, Quận 1, TP. HCM', hint: 'Ví dụ: 123 Đường ABC, Quận XYZ, TP. HCM', minLines: 3 })}</div>` : '';
  return `<div class="t5qm">
    <div class="t5qm-head"><h2>Tạo nhanh khách hàng</h2><button type="button" class="t5qm-x" aria-label="Đóng">${icon('close')}</button></div>
    <p class="t5qm-lead">Chỉ nhập thông tin cần thiết để tiếp tục bán hàng.</p>
    <div class="t5qm-body"><div class="t5qm-seg" role="radiogroup" aria-label="Loại khách hàng">${seg}</div>${nameCtl}${phoneCtl}${more}${extra}</div>
    ${state === 'error' ? `<div class="t5-pad t5-padv8">${banner('error', 'Không thể tạo khách hàng', 'Không thể kết nối để tạo khách hàng. Vui lòng thử lại.')}</div>` : ''}
    <div class="t5qm-cta">${button('Tạo & chọn khách hàng', { full: true, loading: state === 'submitting' || state === 'duplicate' })}</div></div>`;
}

/** Xác nhận bỏ nhập: showVBottomSheet tone danger (tay kéo đỏ); "Bỏ thay đổi chưa lưu?" H4 w700 đỏ; khe 8; câu bodySmall; khe 16; "Bỏ thay đổi" secondary đỏ; khe 8; "Tiếp tục nhập"; khe 8. */
export function quickDiscardSheet() {
  return `<div class="t5-sheetbody16"><h2 class="t5-h4b t5-text-danger">Bỏ thay đổi chưa lưu?</h2>${gap(8)}<p class="t5-small">Thông tin khách hàng đang nhập sẽ không được lưu.</p>${gap(16)}
    ${button('Bỏ thay đổi', { variant: 'secondary', full: true, cls: 't5-btn--sec-danger' })}${gap(8)}${button('Tiếp tục nhập', { variant: 'secondary', full: true })}${gap(8)}</div>`;
}

/** Trùng SĐT: "Có thể khách hàng đã tồn tại" H4 w700; khe 8; banner vàng "Trùng số điện thoại" + "<SĐT> trùng với <tên>."; khe 16; "Chọn khách hàng này" (primary); khe 8; "Vẫn tạo mới" (secondary). Không có khe cuối. */
export function duplicateSheet() {
  return `<div class="t5-sheetbody16"><h2 class="t5-h4b">Có thể khách hàng đã tồn tại</h2>${gap(8)}${banner('warning', 'Trùng số điện thoại', '0912345678 trùng với Nguyễn Văn Hùng.')}${gap(16)}
    ${button('Chọn khách hàng này', { full: true })}${gap(8)}${button('Vẫn tạo mới', { variant: 'secondary', full: true })}</div>`;
}

// ---------------------------------------------------------------- SG-05

/** _previewApplied: Đơn giá → nhập; Giảm tiền → niêm yết − nhập (≥ 0); Giảm % → làm tròn niêm yết × (100 − %) / 100 (0…100, ngoài → null). Giảm tính trên giá NIÊM YẾT, không trên giá đang áp. */
export function previewApplied(mode, input, catalog) {
  if (input == null) return null;
  if (mode === 'unit') return input;
  if (mode === 'amount') return Math.max(0, catalog - input);
  if (input < 0 || input > 100) return null;
  return Math.max(0, Math.round(catalog * (100 - input) / 100));
}

const ADJ = {
  default: { mode: 0, input: 16000, applied: 16000 },
  amount: { mode: 1, input: 3000, applied: 15000 },
  percent: { mode: 2, input: 10, applied: 16200 },
  below: { mode: 0, input: 14000, applied: 14000, below: true },
  'save-private': { mode: 0, input: 15500, applied: 15500, save: true },
  'walk-in': { mode: 0, input: 16000, applied: 16000, walkIn: true },
};
const LIST_PRICE = 18000;
const dot = (n) => String(n).replace(/\B(?=(\d{3})+(?!\d))/g, '.');

/**
 * Điều chỉnh giá iPhone (chốt Impeccable Live 2026-12-04, "số tiền lớn + xem trước"): tiêu đề 18 w700;
 * hàng sản phẩm (ảnh 40 + tên 15 w600 + "Giá niêm yết: 18.000đ/Lon"); thanh phân đoạn iOS "Đơn giá | Giảm tiền | Giảm %";
 * ô nhập lớn viền xanh (chạm mở bàn phím số): "Nhập điều chỉnh" / số 34 w700 dấu chấm + "đ" hoặc "%" / "Áp dụng cho 1 Lon";
 * dải xem trước nền xanh nhạt "Giá áp dụng <giá>/Lon · −<chênh>đ so với niêm yết" (giảm tính trên giá niêm yết) —
 * dưới giá sàn: dải chuyển vàng, thêm "Dưới giá sàn · Giá sàn hiện tại: 15.000đ/Lon" (thay banner);
 * công tắc "Lưu làm giá riêng" + câu mô tả (Khách lẻ → mờ + "Chọn khách hàng để lưu giá riêng."); "Hủy" | "Áp dụng" cao 48.
 */
export function priceAdjustSheet(state = 'default') {
  const a = ADJ[state] || ADJ.default;
  const unit = a.mode === 2 ? '%' : 'đ';
  const diff = LIST_PRICE - a.applied;
  const seg = ['Đơn giá', 'Giảm tiền', 'Giảm %'].map((t, i) => `<button type="button" role="radio" class="${i === a.mode ? 'is-on' : ''}" aria-checked="${i === a.mode}">${t}</button>`).join('');
  const prev = `<div class="t5pa-prev${a.below ? ' is-warn' : ''}"><span>Giá áp dụng</span><b>${dot(a.applied)}đ/Lon</b>${diff > 0 ? `<em>−${dot(diff)}đ so với niêm yết</em>` : ''}
    ${a.below ? `<p class="t5pa-floor">${icon('alert')}<span><b>Dưới giá sàn</b> · Giá sàn hiện tại: 15.000đ/Lon</span></p>` : ''}</div>`;
  // Rà luồng 2026-12-06: dòng đang dùng giá riêng (khách có hồ sơ) mà chưa bật "Lưu làm giá riêng" → nhắc (giá riêng luôn thắng, AC-03).
  const hint = !a.walkIn && !a.save ? `<p class="t5pn-note">${icon('info')}<span>Dòng đang dùng giá riêng — bật <b>Lưu làm giá riêng</b> để đổi giá.</span></p>` : '';
  const save = `<label class="t5pa-save${a.walkIn ? ' is-off' : ''}"><span class="t5pa-txt"><b>Lưu làm giá riêng</b><small>Lưu ngay làm giá riêng cho khách hàng này.</small>${a.walkIn ? '<small>Chọn khách hàng để lưu giá riêng.</small>' : ''}</span>
    <span class="t5pa-sw${a.save ? ' is-on' : ''}" role="switch" aria-checked="${!!a.save}"${a.walkIn ? ' aria-disabled="true"' : ''}><i></i></span></label>`;
  return `<div class="t5pa"><h2>Điều chỉnh giá</h2>
    <div class="t5pa-prod"><span class="t5pa-th">${icon('inventory')}</span><span class="t5pa-pt"><b>Pate cho mèo vị cá ngừ 85g</b><span>Giá niêm yết: 18.000đ/Lon</span>${a.walkIn ? '' : '<span>Giá riêng áp dụng: 16.000đ/Lon</span>'}<span>Giá sàn hiện tại: 15.000đ/Lon</span></span></div>
    <div class="t5pa-seg" role="radiogroup" aria-label="Cách điều chỉnh">${seg}</div>
    <button type="button" class="t5pa-amt" aria-label="Nhập điều chỉnh"><span class="t5pa-lbl">Nhập điều chỉnh</span><span class="t5pa-num">${dot(a.input)}<small>${unit}</small></span><span class="t5pa-lbl">Áp dụng cho 1 Lon</span></button>
    ${prev}${hint}${save}
    <div class="t5pa-btns">${button('Hủy', { variant: 'secondary', full: true })}${button('Áp dụng', { full: true })}</div></div>`;
}

/** confirmBelowFloor (tone warning — tay kéo vẫn xám) / confirmOverwrite: tiêu đề H4 w700; khe 8; câu bodySmall; khe 16; nút xanh đầy ngang; khe 8; "Quay lại". */
export function priceConfirmSheet(kind) {
  const c = kind === 'overwrite'
    ? ['Ghi đè giá riêng hiện có?', 'Giá riêng đang áp dụng sẽ được cập nhật ngay.', 'Ghi đè và áp dụng']
    : ['Xác nhận giá dưới sàn?', 'Giá này cần quyền ghi đè và sẽ được lưu kèm cảnh báo.', 'Xác nhận áp dụng'];
  return `<div class="t5-sheetbody16"><h2 class="t5-h4b">${esc(c[0])}</h2>${gap(8)}<p class="t5-small">${esc(c[1])}</p>${gap(16)}
    ${button(c[2], { full: true })}${gap(8)}${button('Quay lại', { variant: 'secondary', full: true })}</div>`;
}

/** Chạm ô điều chỉnh → showVNumericKeypadSheet(money, "Nhập số tiền" / "Nhập số tiền giảm", "Đơn vị: VND"); % → quantity có thập phân "Nhập phần trăm", "Đơn vị: %". */
export function priceKeypad(kind = 'money') {
  if (kind === 'percent') return keypadSheet({ title: 'Nhập phần trăm', unit: 'Đơn vị: %', value: '10', decimal: true });
  return keypadSheet({ title: 'Nhập số tiền', unit: 'Đơn vị: VND', value: '16.000', money: true });
}
