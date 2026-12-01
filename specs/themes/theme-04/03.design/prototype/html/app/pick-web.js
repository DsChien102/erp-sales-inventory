// PR-05 / 06 / 07 Chọn khách hàng / sản phẩm / đơn vị bán trên web (khung ≥ 1024) — bố cục chốt qua Impeccable Live 2026-12-01
// (phương án 3 "Hộp chọn chồng lên form"), thay màn toàn trang của Flutter. Trang nền: bảng Giá riêng + hộp form (form-web.js).
// Hộp 720: tiêu đề + × | ô tìm (khách, sản phẩm; đơn vị không có) | bảng gọn có tên cột | bấm một dòng là chọn và đóng (không còn nút "Chọn").
// Dòng đang chọn (mở lại khi đã chọn): nền xanh nhạt + ✓. Đang tải / không tìm thấy / lỗi vẽ trong thân bảng, giữ chữ của form.js.
// Chữ mới: tên cột ("Khách hàng", "Liên hệ", "Vai trò", "Sản phẩm", "Giá hiện tại", "Đơn vị cơ bản", "Đơn vị bán", "Giá sàn").
import { button, emptyDesc, emptyMedia, emptyState, emptyTitle, esc, gap, icon, initials, searchBar, skeleton } from './ds.js';
import { CUSTOMERS, PRODUCTS, UNITS, dong } from './data.js';
import { formState } from './form.js';
import { webFormPage } from './form-web.js';

const av = (n) => `<span class="t4pk-av" aria-hidden="true">${esc(initials(n))}</span>`;
const box = () => `<span class="t4pk-av t4pk-av--box" aria-hidden="true">${icon('inventory')}</span>`;
const mono = (v) => (v == null ? '<span class="t4pk-none">—</span>' : `<span class="t4pk-mono">${dong(v)}</span>`);
const check = (on) => `<span class="t4pk-check">${on ? icon('check') : ''}</span>`;

const empty = (ic, title, desc, action = '') => `<div class="t4pk-center">${emptyState({ header: [emptyMedia(ic), emptyTitle(title), emptyDesc(desc)], fill: false, content: action ? `${gap(24)}${button(action)}` : '' })}</div>`;

function modal({ title, search, cols, head, rows, body }) {
  return `<div class="sh-scrim sh-scrim--dialog t4pk-dim"><section class="t4pk-modal" role="dialog" aria-modal="true" aria-label="${esc(title)}" style="--pk-cols:${cols}">
    <header class="t4fd-head"><div><h2>${esc(title)}</h2></div><button type="button" class="t4fd-x" aria-label="Đóng">${icon('close')}</button></header>
    ${search ? `<div class="t4pk-search">${searchBar(search)}</div>` : '<div class="t4pk-gap"></div>'}
    ${body ?? `<div class="t4pk-thead">${head.map(([l, num]) => `<span${num ? ' class="is-num"' : ''}>${l}</span>`).join('')}</div><div class="t4pk-tbody" role="listbox">${rows}</div>`}
  </section></div>`;
}

const tr = (on, cells) => `<button type="button" role="option" aria-selected="${on}" class="t4pk-tr${on ? ' is-on' : ''}">${cells}</button>`;
const skelRows = (n) => Array.from({ length: n }, () => `<div class="t4pk-tr t4pk-tr--skel">${skeleton(32, { radius: 16, w: '32px' })}${skeleton(14, { w: '70%', radius: 4 })}${skeleton(12, { w: '60%', radius: 4 })}${skeleton(18, { w: '70px', radius: 9 })}<span></span></div>`).join('');

/** state: loaded | selected | loading | empty | error (cùng ca với form.js). */
export function webCustomerPick(state) {
  const sel = state === 'selected' ? 'c1' : null;
  const query = state === 'empty' ? 'hoàng long' : '';
  const search = { value: query, hint: 'Tìm tên hoặc số điện thoại khách hàng...', clear: !!query, focused: true };
  const head = [[''], ['Khách hàng'], ['Liên hệ'], ['Vai trò'], ['']];
  const cols = '32px minmax(0,1.4fr) minmax(0,1fr) 110px 20px';
  let body = null; let rows = '';
  if (state === 'error') body = empty('error', 'Đã xảy ra lỗi', 'Không tải được danh sách khách hàng.', 'Thử lại');
  else if (state === 'empty') body = empty('user', 'Không tìm thấy khách hàng', 'Thử từ khóa khác hoặc kiểm tra chính tả.');
  else if (state === 'loading') rows = skelRows(5);
  else rows = CUSTOMERS.map((c) => tr(c.id === sel, `${av(c.name)}<b>${esc(c.name)}</b><span class="t4pk-sub">${esc(c.sub)}</span><span class="t4pk-role">${esc(c.role)}</span>${check(c.id === sel)}`)).join('');
  return `${webFormPage(formState('new'))}${modal({ title: 'Chọn khách hàng', search, cols, head, rows, body })}`;
}

export function webProductPick(state) {
  const sel = state === 'selected' ? 'sp1' : null;
  const query = state === 'empty' ? 'xyz' : '';
  const search = { value: query, hint: 'Tìm tên sản phẩm...', clear: !!query, focused: true };
  const head = [[''], ['Sản phẩm'], ['Giá hiện tại', true], ['Đơn vị cơ bản'], ['']];
  const cols = '32px minmax(0,1.6fr) 120px 120px 20px';
  let body = null; let rows = '';
  if (state === 'error') body = empty('error', 'Đã xảy ra lỗi', 'Không tải được danh sách sản phẩm.', 'Thử lại');
  else if (state === 'empty') body = empty('inventory', 'Không tìm thấy sản phẩm', 'Thử từ khóa khác hoặc kiểm tra chính tả.');
  else if (state === 'loading') rows = skelRows(5);
  else rows = PRODUCTS.map((p) => tr(p.id === sel, `${box()}<b>${esc(p.name)}</b><span class="is-num">${mono(p.listBeforeVat)}</span><span class="t4pk-sub">${p.baseUnit ? esc(p.baseUnit) : '—'}</span>${check(p.id === sel)}`)).join('');
  const bg = { ...formState('new'), customer: 'Công ty TNHH Thú y An Phát' };
  return `${webFormPage(bg)}${modal({ title: 'Chọn sản phẩm', search, cols, head, rows, body })}`;
}

export function webUnitPick(state) {
  const sel = state === 'selected' ? 'u1' : null;
  const head = [['Đơn vị bán'], ['Giá hiện tại', true], ['Giá sàn', true], [''], ['']];
  const cols = 'minmax(0,1fr) 120px 120px 120px 20px';
  let body = null; let rows = '';
  if (state === 'error') body = empty('error', 'Đã xảy ra lỗi', 'Không tải được danh sách đơn vị bán.', 'Thử lại');
  else if (state === 'empty') body = empty('ruler', 'Chưa có đơn vị bán', 'Sản phẩm này chưa được cấu hình đơn vị bán.');
  else if (state === 'loading') rows = skelRows(4);
  else rows = UNITS.map((u) => tr(u.id === sel, `<b>${esc(u.name)}</b><span class="is-num">${mono(u.list)}</span><span class="is-num">${mono(u.floorHidden ? null : u.floor)}</span><span>${u.base ? '<span class="t4pk-role">Đơn vị cơ bản</span>' : ''}</span>${check(u.id === sel)}`)).join('');
  return `${webFormPage(formState('customer-picked'))}${modal({ title: 'Chọn đơn vị bán', search: null, cols, head, rows, body })}`;
}
