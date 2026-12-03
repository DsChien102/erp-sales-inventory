// SCR-055 Báo cáo nhập – xuất – tồn — bản web (≥ 1024), chốt Impeccable Live 2026-12-02 (PA1 "Nhóm nút chọn báo cáo"; lần 2 PA1 "Thẻ bảng có nhóm cột" — dải số + tiêu đề 2 tầng). iPhone giữ report.js.
// Là tab "Báo cáo" của trang Kho web (hub-web.js kho()): bấm tab hiện thẳng báo cáo NXT tháng này (không còn bảng chọn chức năng).
// Hàng công cụ: nhóm nút viên chọn báo cáo [Nhập – xuất – tồn | Lãi gộp | Nhập hàng theo NCC] (chủ cửa hàng; nhân viên chỉ có NXT → không có nhóm nút)
//   | nút kỳ "📅 Tháng 12/2026 ▾" + ô "Tìm sản phẩm"; dòng "khoảng ngày · Số liệu đến …"; bảng Sản phẩm · Đầu kỳ · Nhập · Xuất · Cuối kỳ · (Khả dụng — tháng này)
//   · (Giá trị cuối kỳ — trừ nhân viên) · › (bấm dòng mở thẻ kho); chân: câu "Không cộng…" | "Tổng giá trị cuối kỳ".
import { button, esc, icon, skeleton } from './ds.js';
import { kho, seg } from './hub-web.js';
import { LAST_MONTH, THIS_MONTH, reportPeriodLabel, reportPeriodRange, stockReportRows } from './report.js';

const AS_OF = '01/12/2026 · 09:41';
const REPORTS = ['Nhập – xuất – tồn', 'Lãi gộp', 'Nhập hàng theo NCC'];
const q = (n) => n.toLocaleString('de-DE');
const money = (n) => `${Math.round(n).toLocaleString('de-DE')} đ`;
const period = (p, menu = '') => `<span class="t7nxp-w"><button type="button" class="t7-btn t7-btn--secondary t7rr-period${menu ? ' is-open' : ''}" aria-expanded="${!!menu}">${icon('calendar')}<span>${esc(reportPeriodLabel(p))}</span>${icon('chevronDown')}</button>${menu}</span>`;
// Chọn kỳ web (chốt Live 2026-12-02 PA1 "Thả xuống 320"): thay sheet bằng thả xuống dưới nút kỳ — Tháng này / Tháng trước kèm khoảng ngày (chọn là áp, không "Quay lại"),
// Tùy chọn mở 2 ô Từ ngày | Đến ngày + Quay lại · Áp dụng ngay trong thả xuống. Khoảng ngày dưới mỗi lựa chọn là thêm cho web.
export function periodMenu(mode) {
  const opt = (t, d, on) => `<li class="${on ? 'is-sel' : ''}"><span><b>${t}</b><small class="t7-mono">${d}</small></span>${on ? icon('check') : ''}</li>`;
  const quick = `${opt('Tháng này', reportPeriodRange(THIS_MONTH), mode === 'this')}${opt('Tháng trước', reportPeriodRange(LAST_MONTH), mode === 'last')}`;
  if (mode === 'this' || mode === 'last') return `<div class="t7nxp t7nxp1" role="dialog" aria-label="Chọn kỳ"><ul>${quick}<li class="t7nxp-c"><span><b>Tùy chọn</b><small>Chọn từ ngày – đến ngày</small></span>${icon('chevronRight')}</li></ul></div>`;
  const bad = mode === 'custom-error';
  const date = (l, v, e = false) => `<label class="t7nxp-f"><span class="t7-label">${l}</span><span class="t7-input${e ? ' is-invalid' : ''}"><input type="text" class="t7-mono" value="${v}"${e ? ' aria-invalid="true"' : ''}>${icon('calendar')}</span></label>`;
  return `<div class="t7nxp t7nxp1" role="dialog" aria-label="Chọn kỳ"><ul>${quick}<li class="t7nxp-c is-sel is-open"><span><b>Tùy chọn</b><small>Chọn từ ngày – đến ngày</small></span>${icon('chevronDown')}</li></ul>
    <div class="t7nxp-cust"><div class="t7nxp-2">${date('Từ ngày', bad ? '20/11/2026' : '01/11/2026')}${date('Đến ngày', bad ? '10/11/2026' : '15/11/2026', bad)}</div>${bad ? '<p class="t7-error">Ngày bắt đầu phải trước ngày kết thúc</p>' : ''}
    <footer>${button('Quay lại', { variant: 'secondary', size: 'small' })}${button('Áp dụng', { size: 'small', disabled: bad })}</footer></div></div>`;
}
const search = (value = '') => `<label class="t7hw-search t7rr-search">${icon('search')}<input type="search" value="${esc(value)}" placeholder="Tìm sản phẩm">${value ? `<button type="button" class="t7sw-x" aria-label="Xóa tìm kiếm">${icon('close')}</button>` : '<kbd>/</kbd>'}</label>`;

/** state: this-month | last-month | staff | search-empty | empty | loading | error | denied (như stockReportPage). */
export function webReportPage(state, { staff = state === 'staff', periodMode = '' } = {}) {
  const wrap = (inner) => kho(staff ? 'staff' : 'loaded', 'history', !staff, inner);
  const start = (ic, tone, title, desc, action) => wrap(`<section class="t7hw-card t7hw1-start"><span class="t7hw-ic${tone ? ` t7hw-ic--${tone}` : ''}">${icon(ic)}</span><div><h2>${esc(title)}</h2><p>${esc(desc)}</p>${action}</div></section>`);
  if (state === 'denied') return start('lock', '', 'Bạn chưa có quyền xem báo cáo tồn', 'Liên hệ chủ cửa hàng để được cấp quyền xem Kho.', button('Về Kho', { variant: 'secondary' }));
  const p = state === 'last-month' ? LAST_MONTH : THIS_MONTH;
  const showAvail = p === THIS_MONTH;
  const loading = state === 'loading';
  const tool = (withSearch, value = '', sub = true) => `<div class="t7k-tool">${staff ? '' : seg(REPORTS.map((l, i) => [l, null, i === 0]))}<div class="t7rr-right">${period(p, periodMode ? periodMenu(periodMode) : '')}${withSearch ? search(value) : ''}</div></div>
    ${sub ? `<div class="t7rr-sub">${esc(loading ? reportPeriodRange(p) : `${reportPeriodRange(p)} · Số liệu đến ${AS_OF}`)}</div>` : ''}`;
  const cols = ['Đầu kỳ', 'Nhập', 'Xuất', 'Cuối kỳ', ...(showAvail ? ['Khả dụng'] : []), ...(staff ? [] : ['Giá trị cuối kỳ'])];
  const head = `<thead><tr><th>Sản phẩm</th>${cols.map((c) => `<th class="is-num">${c}</th>`).join('')}<th></th></tr></thead>`;
  if (loading) {
    const sk = `<tr><td>${skeleton(14, { radius: 4, w: '160px' })}</td>${cols.map(() => `<td>${skeleton(14, { radius: 4, w: '50px' })}</td>`).join('')}<td></td></tr>`;
    return wrap(`<section class="t7hw-card">${tool(true)}<table class="t7sw-table t7rr-table">${head}<tbody>${sk.repeat(6)}</tbody></table></section>`);
  }
  if (state === 'error') return wrap(`<section class="t7hw-card">${tool(false)}<div class="t7sw-none"><b>Không tải được báo cáo nhập – xuất – tồn.</b><span>Kiểm tra kết nối rồi thử lại.</span>${button('Thử lại', { variant: 'secondary' })}</div></section>`);
  const none = (action) => `<div class="t7sw-none"><b>Không có biến động trong kỳ</b><span>Đổi khoảng ngày hoặc sản phẩm để xem dữ liệu khác.</span>${button(action, { variant: 'secondary' })}</div>`;
  if (state === 'empty') return wrap(`<section class="t7hw-card">${tool(false)}${none('Xem tháng trước')}</section>`);
  if (state === 'search-empty') return wrap(`<section class="t7hw-card">${tool(true, 'Bravecto')}${none('Xem tất cả')}</section>`);
  const rows = stockReportRows(p === LAST_MONTH ? 'last' : 'this');
  const total = rows.reduce((s, r) => s + (r.value || 0), 0);
  const moved = rows.filter((r) => r.in || r.out).length;
  // Bản chốt lần 2 (Live 2026-12-02 PA1 "Thẻ bảng có nhóm cột"): dải số thay dòng ngày; tiêu đề 2 tầng Số lượng | Giá trị; Nhập "+" xanh, Xuất "−" đỏ;
  // Cuối kỳ kèm chênh so với đầu kỳ; dòng không biến động mờ. Dải số, màu/dấu, chênh lệch là thêm cho web.
  const strip = `<div class="t7cr1-strip t7nx1-s">${[['Kỳ', reportPeriodRange(p)], ['Sản phẩm có biến động', `${moved} / ${rows.length}`], ...(staff ? [] : [['Tổng giá trị cuối kỳ', money(total)]]), ['Số liệu đến', AS_OF]].map(([k, v]) => `<div><span>${k}</span><b class="t7-mono">${esc(v)}</b></div>`).join('')}</div>`;
  const delta = (r) => { const d = r.closing - r.opening; return d === 0 ? '' : `<small class="t7nx-d ${d > 0 ? 'is-up' : 'is-dn'}">${d > 0 ? '+' : '−'}${q(Math.abs(d))}</small>`; };
  const nQty = 4 + (showAvail ? 1 : 0);
  const head2 = `<thead><tr class="t7nx1-g"><th></th><th colspan="${nQty}">Số lượng</th>${staff ? '' : '<th>Giá trị</th>'}<th></th></tr><tr><th>Sản phẩm</th><th class="is-num">Đầu kỳ</th><th class="is-num">Nhập</th><th class="is-num">Xuất</th><th class="is-num">Cuối kỳ</th>${showAvail ? '<th class="is-num">Khả dụng</th>' : ''}${staff ? '' : '<th class="is-num">Cuối kỳ</th>'}<th></th></tr></thead>`;
  const body = rows.map((r) => `<tr class="${r.in || r.out ? '' : 'is-idle'}"><td><span class="t7sw-name"><b>${esc(r.name)}</b><small>${esc(r.code)} · ${esc(r.uom)}</small></span></td><td class="is-num t7-mono">${q(r.opening)}</td><td class="is-num t7-mono t7nx-in">${r.in ? `+${q(r.in)}` : '—'}</td><td class="is-num t7-mono t7nx-out">${r.out ? `−${q(r.out)}` : '—'}</td><td class="is-num"><b class="t7-mono">${q(r.closing)}</b>${delta(r)}</td>${showAvail ? `<td class="is-num t7-mono">${r.available == null ? '—' : q(r.available)}</td>` : ''}${staff ? '' : `<td class="is-num t7-mono">${r.value == null ? '—' : money(r.value)}</td>`}<td class="t7sw-chev">${icon('chevronRight')}</td></tr>`).join('');
  const foot = `<footer class="t7rr-foot"><span>Không cộng các số lượng khác đơn vị thành một tổng giả.</span>${staff ? '' : `<span>Tổng giá trị cuối kỳ <b class="t7-mono">${money(total)}</b></span>`}</footer>`;
  return wrap(`<section class="t7hw-card">${tool(true, '', false)}${strip}<table class="t7sw-table t7sw-table--click t7rr-table t7nx1-t">${head2}<tbody>${body}</tbody></table>${foot}</section>`);
}
