// SCR-008 Thông tin nhận hàng — bản web (≥ 1024), chốt Impeccable Live 2026-12-02 (PA2 "Thanh bước + chọn nhanh NCC"). iPhone giữ receipt.js.
// Trang toàn màn của luồng lập phiếu (quy tắc 2026-12-02): "‹ Kho · Nhận hàng" + "Lập phiếu nhận" + thanh bước 1 Thông tin phiếu · 2 Hàng thực nhận · 3 Rà soát.
// Thẻ 720 giữa trang: "Nhà cung cấp *" — ô tìm + "Nhập gần đây" (lưới 2 cột: tên, mã, ngày nhập gần nhất, nhãn chương trình đang có; bấm là chọn);
// "Số chứng từ" + mô tả. Chân dính đáy: lý do (khi chưa chọn NCC) · Huỷ · "Tiếp tục: Hàng thực nhận".
import { button, esc, fieldDesc, fieldLabel, icon, input, skeleton } from './ds.js';
import { RECEIPTS, SUPPLIERS, discardSheet } from './receipt.js';
import { PROGRAMS } from './supplier.js';

const crumb = `<a class="t7rn-crumb">${icon('chevronLeft')}Kho · Nhận hàng</a>`;
/** Thanh bước luồng lập phiếu (dùng lại cho bước 2, 3 khi thiết kế web). step: 0 | 1 | 2 */
export const receiptSteps = (step) => `<ol class="t7rn-steps">${['Thông tin phiếu', 'Hàng thực nhận', 'Rà soát'].map((t, i) => `<li class="${i === step ? 'is-on' : i < step ? 'is-done' : ''}"><i>${i < step ? icon('check') : i + 1}</i><span>${t}</span></li>`).join('<li class="t7rn-sep" aria-hidden="true"></li>')}</ol>`;
/** Khung trang toàn màn của luồng lập phiếu. */
export const receiptFlowPage = (step, body, foot) => `<div class="t7hw-page t7rn"><div class="t7rn-wrap t7rn-wrap--center">
  <header class="t7rn-head"><div>${crumb}<h1>Lập phiếu nhận</h1></div>${receiptSteps(step)}</header>${body}</div>
  <footer class="t7rn-foot">${foot}</footer></div>`;

const STATUS_TXT = { REACHED: ['Chương trình đạt mốc', 'warning'], ACTIVE: ['Chương trình đang chạy', 'info'] };
const recentOf = (s) => {
  const last = RECEIPTS.find((r) => r.supplier === s.name); // RECEIPTS sắp mới → cũ
  const pr = PROGRAMS.find((p) => p.sup === s.id && STATUS_TXT[p.status]);
  return { ...s, last: last ? last.date : null, badge: pr ? STATUS_TXT[pr.status] : null };
};

/** state: empty | supplier-error | filled | supplier-sheet | discard | loading | load-failed (như receiptHeaderPage). */
export function webReceiptHeaderPage(state) {
  const filled = state === 'filled' || state === 'discard';
  const query = state === 'supplier-sheet' ? 'Phương' : '';
  const sel = filled ? 'av' : null;
  const next = (on) => button('Tiếp tục: Hàng thực nhận', { disabled: !on });
  const foot = (reason, on) => `<span>${esc(reason)}</span>${button('Huỷ', { variant: 'secondary' })}${next(on)}`;
  if (state === 'loading') {
    const body = `<section class="t7hw-card t7rn-card"><div class="t7rn-sec">${skeleton(22, { radius: 6, w: '160px' })}${skeleton(44, { radius: 8 })}<div class="t7rn-list">${skeleton(64, { radius: 10 }).repeat(4)}</div></div><div class="t7rn-sec">${skeleton(22, { radius: 6, w: '120px' })}${skeleton(44, { radius: 8 })}</div></section>`;
    return { page: receiptFlowPage(0, body, foot('', false)), overlay: '' };
  }
  if (state === 'load-failed') {
    const body = `<section class="t7hw-card t7rn-card"><div class="t7sd-center"><span class="t7hw-ic t7hw-ic--danger">${icon('error')}</span><b>Không thể tải dữ liệu</b><p>Vui lòng kiểm tra lại kết nối và thử lại.</p>${button('Thử lại', { variant: 'secondary' })}</div></section>`;
    return { page: receiptFlowPage(0, body, foot('', false)), overlay: '' };
  }
  const list = SUPPLIERS.map(recentOf).filter((s) => !query || s.name.toLowerCase().includes(query.toLowerCase()));
  const opt = (s) => `<button type="button" class="t7rn-opt${s.id === sel ? ' is-on' : ''}" aria-pressed="${s.id === sel}"><span class="t7rn-radio${s.id === sel ? ' is-on' : ''}"></span><span class="t7rn-t"><b>${esc(s.name)}</b><small>${s.code ? `<span class="t7-mono">${s.code}</span> · ` : ''}${s.last ? `Nhập ${s.last}` : 'Chưa nhập'}</small></span>${s.badge ? `<span class="t7-badge t7-badge--sm t7-badge--${s.badge[1]}">${s.badge[0]}</span>` : ''}</button>`;
  const err = state === 'supplier-error';
  const supplier = `<div class="t7rn-sec${err ? ' is-invalid' : ''}"><h2>Nhà cung cấp <i>*</i></h2>
    <label class="t7hw-search">${icon('search')}<input type="search" value="${esc(query)}" placeholder="Tìm tên hoặc mã nhà cung cấp">${query ? `<button type="button" class="t7sw-x" aria-label="Xóa tìm kiếm">${icon('close')}</button>` : ''}</label>
    <p class="t7rn-sub">${query ? `Kết quả cho "${esc(query)}"` : 'Nhập gần đây'}</p>
    <div class="t7rn-list">${list.map(opt).join('')}</div>${err ? '<span class="t7-error">Chọn nhà cung cấp trong danh sách.</span>' : ''}</div>`;
  const doc = `<div class="t7rn-sec"><div class="t7-field">${fieldLabel('Số chứng từ')}${input({ value: filled ? 'HĐ 0001523' : '', hint: 'VD: HĐ 0001523' })}${fieldDesc('Số hoá đơn hoặc phiếu giao hàng từ nhà cung cấp (nếu có).')}</div></div>`;
  const body = `<section class="t7hw-card t7rn-card">${supplier}${doc}</section>`;
  // supplier-error: Flutter cho bấm "Tiếp tục" rồi báo lỗi → nút vẫn sáng, lỗi dưới danh sách.
  const page = receiptFlowPage(0, body, sel ? foot('', true) : err ? foot('', true) : foot('Chọn nhà cung cấp để tiếp tục', false));
  return { page, overlay: state === 'discard' ? discardSheet(1280) : '' };
}
