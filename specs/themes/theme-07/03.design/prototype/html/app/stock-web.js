// SCR-001 Tồn kho & khả dụng — bản web (≥ 1024), chốt Impeccable Live 2026-12-02 (phương án 1 "Bảng đủ ngang"). iPhone giữ stock.js.
// Là tab "Tồn kho" của trang Kho web (hub-web.js kho(): đầu trang "Kho" + thanh tab) — người dùng chốt 2026-12-02 bỏ trang riêng;
// thẻ bảng: hàng công cụ = nhóm nút viên lọc có số (seg, chốt Live lần 3 PA1) + ô tìm 320 bên phải · bảng Sản phẩm · Khả dụng · Tồn vật lý · Ngưỡng / mục tiêu · Lô gần hạn nhất · Chỉ báo · ›.
// Bỏ cột chi tiết bên phải của Flutter: bấm dòng mở Chi tiết tồn (SCR-003).
import { button, esc, icon, skeleton } from './ds.js';
import { PRODUCTS, STOCK_FILTERS, filterCount, visibleProducts } from './data.js';
import { indicatorBadge } from './stock.js';
import { kho, seg } from './hub-web.js';

const tabs = (sel = 'all', noCount = false) => seg(STOCK_FILTERS.map(([k, l, i]) => [l, noCount ? null : filterCount(PRODUCTS, i), k === sel]));
const search = (value = '') => `<label class="t7hw-search t7k-search">${icon('search')}<input type="search" value="${esc(value)}" placeholder="Tên, mã sản phẩm hoặc mã vạch">${value ? `<button type="button" class="t7sw-x" aria-label="Xóa tìm kiếm">${icon('close')}</button>` : '<kbd>/</kbd>'}</label>`;
const name = (p) => `<span class="t7sw-name"><b>${esc(p.name)}</b><small>${esc(p.code)}${p.lotTracked ? ' · theo lô' : ''}</small></span>`;
const nearestLot = (p) => {
  const l = p.lots.find((x) => x.expired) || p.lots.find((x) => x.near) || p.lots[0];
  if (!l) return '<span class="t7sw-muted">—</span>';
  return `<span class="t7sw-lot${l.expired ? ' is-danger' : l.near ? ' is-warn' : ''}"><b class="t7-mono">${esc(l.expiry)}</b><small>Lô ${esc(l.code)}</small></span>`;
};
const threshold = (p) => (p.threshold == null ? '<span class="t7sw-muted">Chưa đặt</span>' : `<span class="t7-mono">${p.threshold} / ${p.target}</span>`);
const avail = (p) => `<b class="t7-mono t7sw-q${p.available === 0 ? ' is-danger' : ''}">${formatN(p.available)}</b><small class="t7sw-uom">${esc(p.uom)}</small>`;
const formatN = (n) => n.toLocaleString('de-DE');
const foot = (n) => `<footer class="t7sw-foot">Hiển thị ${n} / ${PRODUCTS.length} sản phẩm</footer>`;

// ---------------------------------------------------------------- bảng đủ ngang (chốt PA1)
const STATES = { loaded: ['all', ''], 'filter-low': ['low', ''], search: ['all', 'amox'], 'no-result': ['expired', 'royal'], selected: ['all', ''], stale: ['all', ''] };

/** state: loaded | filter-low | search | no-result | selected | stale | empty | loading | error | denied */
export function webStockListPage(state, { staff = false } = {}) {
  const wrap = (inner) => kho(state === 'empty' ? 'not-activated' : staff ? 'staff' : 'loaded', 'inventory', !staff, inner);
  if (state === 'denied') return wrap(`<section class="t7hw-card t7hw1-start"><span class="t7hw-ic">${icon('lock')}</span><div><h2>Bạn chưa có quyền xem tồn kho</h2><p>Bạn chưa được cấp quyền xem tồn kho. Liên hệ chủ cửa hàng nếu cần.</p>${button('Về Kho', { variant: 'secondary' })}</div></section>`);
  if (state === 'empty') return wrap(`<section class="t7hw-card t7hw1-start"><span class="t7hw-ic">${icon('inbox')}</span><div><h2>Chưa có dữ liệu tồn kho</h2><p>Kho chưa có hàng. Lập phiếu nhận đầu tiên để bắt đầu theo dõi tồn kho.</p>${button('Lập phiếu nhận')}</div></section>`);
  if (state === 'error') return wrap(`<section class="t7hw-card t7hw1-start"><span class="t7hw-ic t7hw-ic--danger">${icon('error')}</span><div><h2>Không thể tải dữ liệu tồn kho</h2><p>Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại mạng.</p>${button('Thử lại', { variant: 'secondary' })}</div></section>`);
  const tableHead = '<thead><tr><th>Sản phẩm</th><th class="is-num">Khả dụng</th><th class="is-num">Tồn vật lý</th><th class="is-num">Ngưỡng / mục tiêu</th><th>Lô gần hạn nhất</th><th>Chỉ báo</th><th></th></tr></thead>';
  if (state === 'loading') {
    const sk = `<tr>${[180, 60, 60, 70, 90, 100, 0].map((w) => `<td>${w ? skeleton(14, { radius: 4, w: `${w}px` }) : ''}</td>`).join('')}</tr>`;
    return wrap(`<section class="t7hw-card"><div class="t7k-tool">${tabs('all', true)}${search()}</div><table class="t7sw-table">${tableHead}<tbody>${sk.repeat(6)}</tbody></table></section>`);
  }
  const [filter, query] = STATES[state] || STATES.loaded;
  const ind = STOCK_FILTERS.find(([k]) => k === filter)[2];
  const list = visibleProducts(PRODUCTS, ind, query);
  const stale = state === 'stale' ? `<div class="t7sw-stale">${icon('alert')}<span><b>Dữ liệu có thể đã cũ.</b> Hãy làm mới trước khi sử dụng.</span>${button('Làm mới', { variant: 'secondary', size: 'small' })}</div>` : '';
  const body = list.length
    ? `<table class="t7sw-table t7sw-table--click">${tableHead}<tbody>${list.map((p) => `<tr${state === 'selected' && p.id === 'tylo' ? ' class="is-hover"' : ''}><td>${name(p)}</td><td class="is-num">${avail(p)}</td><td class="is-num"><span class="t7-mono">${formatN(p.physical)}</span></td><td class="is-num">${threshold(p)}</td><td>${nearestLot(p)}</td><td>${indicatorBadge(p, ind)}</td><td class="t7sw-chev">${icon('chevronRight')}</td></tr>`).join('')}</tbody></table>${foot(list.length)}`
    : `<div class="t7sw-none"><b>Không có kết quả phù hợp</b><span>Thử tên, mã sản phẩm hoặc chọn bộ lọc khác.</span>${button('Xóa tìm kiếm và bộ lọc', { variant: 'secondary' })}</div>`;
  return wrap(`${stale}<section class="t7hw-card"><div class="t7k-tool">${tabs(filter)}${search(query)}</div>${body}</section>`);
}
