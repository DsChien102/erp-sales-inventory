// SG-08 Đơn hàng trên web (khung ≥ 1024, trong thanh bên) — bố cục chốt qua Impeccable Live 2026-12-01 (phương án 1 "Bảng đủ ngang"),
// cùng ngôn ngữ bảng Đơn nháp web (drafts-web.js) và Giá riêng TH-04. iPhone / cửa sổ hẹp giữ orders.js.
// Lệch so với Flutter / đặc tả (ghi để plan Flutter quyết):
//   - Đầu trang: tiêu đề 28 "Đơn hàng" + "n đơn hàng"; nút "Tạo đơn bán hàng" ở đầu trang thay nút + nổi.
//   - 3 chip nhanh thành tab có số (Tất cả / Còn phải thu / Chưa phát hành HĐĐT); tab đang chọn hiện tổng thật, tab khác số mẫu (cần RPC đếm).
//     Tab không còn bị đếm là "bộ lọc" (Flutter đếm chip nhanh vào badge lọc).
//   - Nút lọc thành nút chữ "Bộ lọc" (+ số bộ lọc); bộ lọc mở bảng nổi dưới nút (kiểu TH-04 PR-02 list-web.js), không phủ tối.
//   - Bảng 5 cột (bỏ cột Thời gian qua Live 2026-12-01; giờ HH:mm nằm dưới số đơn như thẻ Flutter): Số đơn · Khách hàng (+ SĐT) · Tổng tiền · Thanh toán (mới: Đã thanh toán / Còn phải thu / Chưa thu, suy từ settlement)
//     · Trạng thái (Hoàn tất / Đã hủy). Đơn hủy: tổng tiền gạch ngang. Chân "Hiển thị n / tổng đơn hàng" (chuỗi mới).
//   - Sửa nút "Thu lai" → "Thử lại" (lỗi tải thêm).
import { badge, button, emptyDesc, emptyMedia, emptyState, emptyTitle, esc, gap, icon, initials, searchBar, skeleton } from './ds.js';
import { money, orderTimeLabel } from './data.js';
import { FILTER_GROUPS, activeFilterCount, listCustomerLabel, listState, noResultDescription } from './orders.js';

const TABS = [['Tất cả', 128], ['Còn phải thu', 7], ['Chưa phát hành HĐĐT', 12]];
const SETTLE = { paid: ['Đã thanh toán', 'success'], partiallyPaid: ['Còn phải thu', 'warning'], unpaid: ['Chưa thu', 'warning'] };

function head(sub) {
  return `<div class="t5w-head t5o-head"><div class="t5w-head__t"><h1>Đơn hàng</h1>${sub ? `<p>${esc(sub)}</p>` : ''}</div><button type="button" class="t5-btn t5-btn--primary t5w-cta">${icon('plus')}<span>Tạo đơn bán hàng</span></button></div>`;
}

function tabs(st, loading) {
  return `<div class="t5w-tabs" role="tablist">${TABS.map(([l, n], i) => {
    const on = i === st.preset;
    const count = loading ? null : on ? st.total : n;
    return `<button type="button" role="tab" aria-selected="${on}" class="t5w-tab${on ? ' is-on' : ''}"><span>${l}</span>${count != null ? `<b>${count}</b>` : ''}</button>`;
  }).join('')}</div>`;
}

function tools(st) {
  const n = activeFilterCount(st.filters);
  return `<div class="t5w-tools t5o-tools"><div class="t5w-search">${searchBar({ value: st.query, hint: 'Tìm đơn hàng, khách hàng, SĐT', clear: !!st.query })}</div>
    <button type="button" class="t5o-tool${n ? ' is-active' : ''}" aria-label="Lọc đơn hàng">${icon('tune')}<span>Bộ lọc</span>${n ? `<b>${n}</b>` : ''}</button></div>`;
}

const HEAD = '<div class="t5w-tr t5w-tr--head t5o-tr"><span>Số đơn</span><span>Khách hàng</span><span class="is-num">Tổng tiền</span><span>Thanh toán</span><span>Trạng thái</span><span></span></div>';

function row(o) {
  const void_ = o.status === 'cancelled';
  const settle = void_ ? '<span class="t5o-dash">—</span>' : `<span class="t5o-settle is-${SETTLE[o.settlement][1]}">${SETTLE[o.settlement][0]}</span>`;
  return `<div class="t5w-tr t5o-tr" tabindex="0" role="button" aria-label="${esc(o.number)}">
    <span class="t5o-nocell"><b class="t5o-no">${esc(o.number)}</b><small>${esc(orderTimeLabel(o))}</small></span>
    <span class="t5w-cust"><span class="t5w-av" aria-hidden="true">${esc(o.customer ? initials(o.customer) : 'KL')}</span><span><b>${esc(listCustomerLabel(o))}</b><small${o.phone ? '' : ' class="is-muted"'}>${esc(o.phone || 'Không có số điện thoại')}</small></span></span>
    <span class="is-num t5w-total${void_ ? ' is-void' : ''}">${money(o.total)}</span>
    <span>${settle}</span><span>${badge(void_ ? 'Đã hủy' : 'Hoàn tất', { tone: void_ ? 'danger' : 'success', small: true })}</span><span class="t5w-act"><i class="t5w-go">${icon('chevronRight')}</i></span></div>`;
}

const skelRow = () => `<div class="t5w-tr t5o-tr t5w-tr--skel"><span class="t5o-nocell">${skeleton(14, { w: '84px', radius: 4 })}${skeleton(12, { w: '40px', radius: 4 })}</span><span class="t5w-cust">${skeleton(32, { radius: 16, w: '32px' })}<span>${skeleton(14, { w: '150px', radius: 4 })}${skeleton(12, { w: '90px', radius: 4 })}</span></span><span class="is-num">${skeleton(14, { w: '84px', radius: 4 })}</span>${skeleton(12, { w: '80px', radius: 4 })}${skeleton(20, { w: '72px', radius: 10 })}<span></span></div>`;

const box = ({ media, title, desc, action = '', tone = '' }) => `<div class="t5w-center">${emptyState({ header: [emptyMedia(media), emptyTitle(title), emptyDesc(desc)], content: action ? `${gap(8)}${action}` : '', tone, fill: false })}</div>`;

function body(state, st) {
  if (state === 'loading') return `${HEAD}<div class="t5w-rows">${skelRow().repeat(7)}</div>`;
  if (state === 'error') return box({ media: 'circleX', tone: 'danger', title: 'Không thể tải danh sách', desc: 'Không thể tải danh sách đơn hàng.', action: button('Thử lại', { variant: 'tertiary', cls: 't5-btn--fg-danger' }) });
  if (state === 'empty') return box({ media: 'info', title: 'Chưa có đơn hàng', desc: 'Đơn hàng hoàn tất sẽ xuất hiện tại đây.' });
  if (state.startsWith('no-result')) return box({ media: 'search', title: 'Không tìm thấy đơn hàng', desc: noResultDescription(st.query), action: button((st.query || '').trim() ? 'Xóa tìm kiếm' : 'Xóa bộ lọc', { variant: 'tertiary' }) });
  let tail = '';
  if (st.more === 'loading') tail = skelRow();
  if (st.more === 'error') tail = `<div class="t5o-more"><span>Không thể tải thêm đơn hàng. Vui lòng thử lại.</span>${button('Thử lại', { size: 'small', variant: 'secondary' })}</div>`;
  return `${HEAD}<div class="t5w-rows"${st.more ? ' data-scroll-end' : ''}>${st.items.map(row).join('')}${tail}</div>
    <div class="t5w-foot">Hiển thị <b>${st.items.length}</b> / ${st.total} đơn hàng</div>`;
}

/** Trang SG-08 web (nằm trong vùng nội dung của khung có thanh bên). panel: HTML bảng lọc nổi. */
export function webOrderListPage(state, { panel = '' } = {}) {
  if (state === 'blocked') {
    const inner = emptyState({ header: [emptyMedia('alert'), emptyTitle('Không có quyền xem đơn hàng'), emptyDesc('Tài khoản của bạn không có quyền truy cập danh sách đơn hàng trong phạm vi này.')], tone: 'warning', content: `${gap(8)}${button('Quay lại', { variant: 'tertiary', cls: 't5-btn--fg-warning' })}`, fill: false });
    return `<div class="t5-area"><div class="t5-page t5w t5o"><div class="t5w-head t5o-head"><div class="t5w-head__t"><h1>Đơn hàng</h1></div></div><div class="t5w-card"><div class="t5w-center">${inner}</div></div></div></div>`;
  }
  const st = listState(state);
  const loading = state === 'loading';
  const sub = loading ? 'Đang tải…' : state === 'error' ? '' : `${st.total} đơn hàng`;
  const initialError = state === 'error';
  return `<div class="t5-area"><div class="t5-page t5w t5o">${head(sub)}<div class="t5w-card">${initialError ? '' : tabs(st, loading)}${initialError ? '' : tools(st)}${body(state, st)}</div>${panel}</div></div>`;
}

/**
 * Bộ lọc web: bảng nổi 640 dưới nút "Bộ lọc" (không phủ tối) — mỗi nhóm một hàng: tên | nút phân đoạn chọn một; chân "Đang chọn n bộ lọc" · "Đặt lại" · "Áp dụng".
 * Theo mẫu TH-04 PR-02 web đã chốt; giữ nhóm + chữ của filterSheet.
 */
export function webOrderFilterPanel(selected = [0, 0, 0, 0, 0]) {
  const n = selected.filter((x) => x !== 0).length;
  const rows = FILTER_GROUPS.map(([title, opts], g) => `<div class="t5of-row"><span class="t5of-row__t">${esc(title)}</span><div class="t5of-seg" role="group" aria-label="${esc(title)}">${opts.map((o, i) => `<button type="button" class="t5of-seg__o${i === selected[g] ? ' is-on' : ''}" aria-pressed="${i === selected[g]}">${esc(o)}</button>`).join('')}</div></div>`).join('');
  return `<div class="sh-scrim t5of-scrim"><section class="t5of" role="dialog" aria-label="Bộ lọc đơn hàng"><div class="t5of-body">${rows}</div>
    <footer class="t5of-foot"><span>Đang chọn ${n} bộ lọc</span>${button('Đặt lại', { variant: 'tertiary' })}${button('Áp dụng')}</footer></section></div>`;
}
