// SG-02 Soạn đơn trên web (khung ≥ 1024) — bố cục chốt qua Impeccable Live 2026-12-01 (phương án 1 "Hai cột", cột thanh toán 380),
// thay cột 720 + thanh tổng đáy của Flutter. iPhone / cửa sổ hẹp giữ compose.js. Route /sales/compose vẫn ngoài khung (không thanh bên).
// Trái: ô tìm (menu kết quả nổi dưới ô), bảng dòng hàng. Không có nút quét camera trên web (bỏ qua Live 2026-12-01): máy quét USB gõ thẳng vào ô tìm. Phải (380): khách hàng, ghi chú, tóm tắt thanh toán + nút.
// Lệch so với Flutter / đặc tả (ghi để plan Flutter quyết):
//   - Đầu trang: nút ← + "Tạo đơn hàng" 24; "Đơn nháp (N)" thành nút viền có icon ở bên phải.
//   - Dòng hàng thành bảng: Sản phẩm (ảnh 40 + tên + cảnh báo tồn) · Đơn giá · Số lượng (− n +) · Thành tiền (cột mới) · nút Chiết khấu / Xóa
//     hiện sẵn (thay vuốt trái). Giá áp dụng ≠ niêm yết: hiện giá niêm yết gạch ngang (thay dải chéo "%").
//   - Thẻ tóm tắt gộp "Thành tiền" và thanh "Khách phải trả" thành một ô "Khách phải trả" (nền xanh nhạt); "Thanh toán" (lớn) trên "Lưu nháp".
//   - Toast nằm giữa đáy trang (không còn thanh tổng đáy).
import { banner, button, emptyDesc, emptyMedia, emptyState, emptyTitle, esc, icon, iconBox, initials, searchBar, skeleton, smallLoading, textAreaCounter, toast } from './ds.js';
import { PRODUCTS, money, totals } from './data.js';
import { composeState, searchMenu, stockWarning } from './compose.js';

function head(st) {
  const drafts = st.countLoading ? skeleton(40, { w: '132px', radius: 8 }) : `<button type="button" class="t5c-ghost">${icon('fileText')}<span>Đơn nháp (${st.draftCount})</span></button>`;
  return `<div class="t5c-head"><button type="button" class="t5c-back" aria-label="Quay lại">${icon('arrowLeft')}</button><h1>Tạo đơn hàng</h1><span class="t5c-grow"></span>${drafts}</div>`;
}

function searchRow(s) {
  const value = { results: '', loading: 'amox', empty: 'xyz', error: 'pate' }[s] ?? '';
  const sb = searchBar({ value, hint: 'Tìm tên, SKU hoặc barcode', clear: !!value && s !== 'loading', focused: !!s });
  const withLoad = s === 'loading' ? sb.replace('</label>', `<span class="t5-search__suffix">${smallLoading()}</span></label>`) : sb;
  return `<div class="t5c-search t5-searchwrap"><div class="t5c-search__row">${withLoad}</div>${s && s !== 'loading' ? searchMenu(s) : ''}</div>`;
}

/** Ô số lượng web: − | ô nhập gõ trực tiếp | + (không có bàn phím số như iPhone — bỏ qua Live 2026-12-01). editing → viền xanh như đang gõ. */
const qty = (q, editing = false) => `<span class="t5c-qty${editing ? ' is-edit' : ''}"><button type="button" aria-label="Giảm">−</button><input type="text" inputmode="numeric" value="${q}" aria-label="Số lượng"><button type="button" aria-label="Tăng">${icon('plus')}</button></span>`;

function row(l, editId) {
  const w = stockWarning(l.stock, l.unit);
  return `<div class="t5c-tr">
    <span class="t5c-prod">${iconBox({ ic: 'inventory', size: 40, iconSize: 20, radius: 8, cls: 't5-ibox--alt' })}<span><b>${esc(l.name)}</b>${w ? `<em class="t5c-warn is-${w.tone}">${esc(w.text)}</em>` : ''}</span></span>
    <span class="t5c-price is-num"><b>${money(l.price)}</b>${l.price !== l.list ? `<s>${money(l.list)}</s>` : ''}<small>/${esc(l.unit)}</small></span>
    <span class="is-c">${qty(l.qty, l.id === editId)}</span>
    <span class="is-num t5c-amt">${money(l.price * l.qty)}</span>
    <span class="t5c-acts"><button type="button" aria-label="Chiết khấu">${icon('tag')}</button><button type="button" class="is-del" aria-label="Xóa">${icon('trash')}</button></span></div>`;
}

const TABLE_HEAD = '<div class="t5c-tr t5c-tr--head"><span>Sản phẩm</span><span class="is-num">Đơn giá</span><span class="is-c">Số lượng</span><span class="is-num">Thành tiền</span><span></span></div>';

function cart(st, editId) {
  if (!st.lines.length) {
    return `<div class="t5c-empty">${emptyState({ header: [emptyMedia('info'), emptyTitle('Chưa có sản phẩm trong đơn'), emptyDesc('Tìm theo tên, SKU hoặc quét barcode bằng máy quét.')], fill: false })}</div>`;
  }
  return `<div class="t5c-table">${TABLE_HEAD}<div class="t5c-rows">${st.lines.map((l) => row(l, editId)).join('')}</div></div>`;
}

function customer(c) {
  const sub = c.walkIn ? 'Không bắt buộc thông tin' : (c.phone || 'Chưa có số điện thoại');
  const av = c.walkIn ? `<span class="t5c-av is-walkin" aria-hidden="true">${icon('user')}</span>` : `<span class="t5c-av" aria-hidden="true">${esc(initials(c.name))}</span>`;
  return `<div class="t5c-cust">${av}<div><b>${esc(c.name)}</b><span>${esc(sub)}</span></div><span class="t5c-grow"></span><button type="button" class="t5c-link">${c.walkIn ? 'Chọn KH' : 'Đổi KH'}</button><i class="t5c-vr"></i><button type="button" class="t5c-link">Tạo KH</button></div>`;
}

function note(st) {
  const summary = `<summary><span><b>Ghi chú đơn hàng</b>${st.noteOpen ? '' : `<small>${esc(st.note || 'Chưa có ghi chú')}</small>`}</span>${icon('chevronDown')}</summary>`;
  return `<details class="t5c-note"${st.noteOpen ? ' open' : ''}>${summary}${st.noteOpen ? `<div class="t5c-note__body">${textAreaCounter({ value: st.note, hint: 'VD: Giao trước 16:00', lines: 3, max: 500 })}</div>` : ''}</details>`;
}

function summary(st, t) {
  const empty = !st.lines.length;
  const busy = st.refreshing;
  const kv = (a, b, cls = '') => `<div class="t5c-kv${cls}"><span>${esc(a)}</span><b>${esc(b)}</b></div>`;
  return `<section class="t5c-panel t5c-pad t5c-sum"><h3>Tóm tắt thanh toán</h3>
    ${kv(`Tổng tiền hàng (${t.count} sản phẩm)`, money(t.merchandise))}${kv('Giảm giá', t.discount > 0 ? `-${money(t.discount)}` : money(0), t.discount > 0 ? ' is-danger' : '')}
    <div class="t5c-due"><span>Khách phải trả</span>${busy ? skeleton(28, { w: '120px', radius: 8 }) : `<b>${esc(money(t.net))}</b>`}</div>
    <div class="t5c-btns">${button('Thanh toán', { full: true, disabled: empty || busy, loading: busy, cls: 't5c-pay' })}${button('Lưu nháp', { variant: 'secondary', full: true, disabled: empty || busy, cls: 't5-btn--sec-success' })}</div></section>`;
}

/** Trang SG-02 web: đầu trang + 2 cột (giỏ hàng | thanh toán 380). */
export function webComposePage(state, { toastHtml = '', editQty = '' } = {}) {
  if (state === 'loading') {
    return `<div class="t5-page t5c">${head({ draftCount: 0, countLoading: true })}<div class="t5-center"><span class="t5-spin t5-spin--material"></span></div></div>`;
  }
  const st = composeState(state);
  const t = totals(st.lines);
  const side = `<section class="t5c-panel t5c-pad t5c-custp">${customer(st.customer)}
      ${st.customer.orgNoTax ? banner('warning', 'Khách tổ chức chưa có mã số thuế', 'Vẫn có thể bán hàng nhưng chưa thể phát hành hóa đơn điện tử.') : ''}
      ${st.pricingMessage ? `<p class="t5-small t5-text-warning">${esc(st.pricingMessage)}</p>` : ''}</section>
    <section class="t5c-panel">${note(st)}</section>${summary(st, t)}`;
  return `<div class="t5-page t5c">${head(st)}<div class="t5c-grid">
    <section class="t5c-panel t5c-cart">${searchRow(st.search)}${cart(st, editQty)}</section>
    <aside class="t5c-side">${side}</aside></div>${toastHtml}</div>`;
}

/** Toast web: giữa đáy trang. */
export const webComposeToast = (type, title, message) => toast(type, title, message, { bottom: 24 });

/**
 * "Đơn có thay đổi chưa lưu" trên web — hộp 460 giữa màn (chốt Impeccable Live 2026-12-01, phương án 2), thay sheet đáy.
 * Đầu hộp: tiêu đề H3 + nút × "Đóng" (= tiếp tục soạn). 3 dòng lựa chọn giữ chữ của leaveSheet nhưng đổi thứ tự:
 * "Lưu nháp và đóng" (icon nền xanh nhạt, lựa chọn chính) · "Tiếp tục soạn đơn" · vạch kẻ · "Bỏ thay đổi và đóng" (chữ + icon đỏ).
 */
export function webLeaveDialog() {
  const opt = (ic, t, s, cls = '') => `<button type="button" class="t5lv-opt${cls}"><i>${icon(ic)}</i><span><b>${esc(t)}</b><small>${esc(s)}</small></span>${icon('chevronRight')}</button>`;
  return `<div class="sh-scrim t5lv-scrim"><section class="t5lv" role="dialog" aria-modal="true" aria-label="Đơn có thay đổi chưa lưu">
    <div class="t5lv-head"><h2>Đơn có thay đổi chưa lưu</h2><button type="button" class="t5lv-x" aria-label="Đóng">${icon('close')}</button></div>
    <div class="t5lv-list">${opt('save', 'Lưu nháp và đóng', 'Lưu thay đổi rồi thoát', ' is-main')}${opt('edit', 'Tiếp tục soạn đơn', 'Giữ nguyên dữ liệu và quay lại đơn')}<div class="t5lv-sep"></div>${opt('trash', 'Bỏ thay đổi và đóng', 'Không lưu các thay đổi', ' is-danger')}</div>
  </section></div>`;
}

/**
 * SG-03 "Chọn đơn vị bán" trên web — hộp 440 giữa màn (chốt Impeccable Live 2026-12-01, phương án 1), thay sheet đáy cao cố định 1/3 màn.
 * Đầu hộp: tiêu đề H3 + tên sản phẩm (mới — Flutter không ghi) + nút × "Đóng". Mỗi dòng: radio · tên đơn vị + "Tồn N" · giá (mono) bên phải;
 * dòng chọn nền xanh nhạt viền xanh. Chân phải: "Hủy" | "Xác nhận". Cao theo nội dung (thấy đủ mọi đơn vị, không cuộn).
 */
export function webUnitDialog(selectedIdx = 0, product = PRODUCTS[3]) {
  const rows = product.units.map((u, i) => {
    const on = i === selectedIdx;
    return `<button type="button" role="radio" aria-checked="${on}" class="t5un-row${on ? ' is-on' : ''}"><span class="t5un-radio"></span><span><b>${esc(u.name)}</b><small>Tồn ${u.stock}</small></span><span class="t5un-num">${money(u.price)}</span></button>`;
  }).join('');
  return `<div class="sh-scrim t5un-scrim"><section class="t5un" role="dialog" aria-modal="true" aria-label="Chọn đơn vị bán">
    <div class="t5un-head"><div><h2>Chọn đơn vị bán</h2><p>${esc(product.name)}</p></div><button type="button" class="t5un-x" aria-label="Đóng">${icon('close')}</button></div>
    <div class="t5un-list" role="radiogroup">${rows}</div>
    <div class="t5un-foot"><button type="button" class="t5-btn t5-btn--secondary"><span>Hủy</span></button><button type="button" class="t5-btn t5-btn--primary"><span>Xác nhận</span></button></div>
  </section></div>`;
}
