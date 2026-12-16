// SCR-042 Kiểm kê kho — bản web (≥ 1024), chốt Impeccable Live 2026-12-02 lần 2 (PA3 "Bảng chia nhóm có nút làm ngay"; thay PA1 cùng ngày). iPhone giữ stocktake.js.
// Là tab "Kiểm kê" của trang Kho web (hub-web.js kho()): bấm tab hiện thẳng danh sách phiên.
// Thẻ: hàng công cụ = ô tìm (mã phiên, phạm vi, người đếm) | nút chính duy nhất "+ Tạo phiên kiểm kê"; bỏ nhóm nút lọc — bảng tự chia
// hai nhóm "Cần làm" (Đang đếm, Đếm lại) và "Đã kết thúc" (Đã xong, Đã hủy). Cột Phiên · Phạm vi · Người đếm · Tiến độ / Kết quả
// (đang đếm "3/10" + thanh; "n mặt hàng lệch" vàng / "Khớp sổ" / "Dừng ở 4/10") · Mở lúc · Tình trạng · nút làm ngay theo tình trạng
// (Tiếp tục đếm / Đếm lại = phụ; Xem kết quả / Xem = chữ). Chân: "Phiên đã kết thúc giữ 12 tháng gần nhất".
import { badge, button, esc, icon, skeleton } from './ds.js';
import { kho } from './hub-web.js';
import { SESSIONS } from './stocktake.js';

const BADGE = { counting: ['Đang đếm', 'info'], recount: ['Đếm lại', 'warning'], completed: ['Đã xong', 'success'], cancelled: ['Đã hủy', 'neutral'] };
const ACT = { counting: ['Tiếp tục đếm', 'secondary'], recount: ['Đếm lại', 'secondary'], completed: ['Xem kết quả', 'tertiary'], cancelled: ['Xem', 'tertiary'] };
const OPEN = ['counting', 'recount'];
const addBtn = () => button('Tạo phiên kiểm kê').replace('<span>Tạo phiên kiểm kê</span>', `${icon('plus')}<span>Tạo phiên kiểm kê</span>`);
const search = (value = '') => `<label class="t7hw-search t7sl-search">${icon('search')}<input type="search" value="${esc(value)}" placeholder="Tìm theo mã phiên, phạm vi, người đếm">${value ? `<button type="button" class="t7sw-x" aria-label="Xóa tìm kiếm">${icon('close')}</button>` : '<kbd>/</kbd>'}</label>`;
const head = '<thead><tr><th>Phiên</th><th>Phạm vi</th><th>Người đếm</th><th>Tiến độ / Kết quả</th><th>Mở lúc</th><th>Tình trạng</th><th></th></tr></thead>';
const result = (r) => {
  if (r.status === 'counting') return `<span class="t7sl-prog"><span class="t7-mono">${r.counted}/${r.lines}</span><i><b style="width:${(r.counted / r.lines) * 100}%"></b></i></span>`;
  if (r.status === 'cancelled') return `<span class="t7sl-ok">Dừng ở ${r.counted}/${r.lines}</span>`;
  return r.variance ? `<span class="t7sl-var">${r.variance} mặt hàng lệch</span>` : '<span class="t7sl-ok">Khớp sổ</span>';
};
const row = (r) => `<tr><td><b class="t7-mono t7sl-code">${esc(r.code)}</b></td><td>${esc(r.scope)}</td><td>${esc(r.counter)}</td><td>${result(r)}</td><td><span class="t7-mono">${esc(r.opened)}</span></td>
  <td>${badge(BADGE[r.status][0], { tone: BADGE[r.status][1] })}</td><td class="t7sl-act">${button(ACT[r.status][0], { variant: ACT[r.status][1], size: 'small' })}</td></tr>`;
const group = (title, list) => (list.length ? `<tr class="t7sl-g"><td colspan="7">${title} <em>${list.length}</em></td></tr>${list.map(row).join('')}` : '');

/** state: loaded | filter-counting (web: tìm "Bảo") | filter-empty (tìm không ra) | empty | loading | error. */
export function webStocktakeListPage(state, { staff = false, sessions = SESSIONS } = {}) {
  // Số trên tab theo ca (rà luồng 2026-12-06): chưa có phiên → tab Kiểm kê không số.
  const wrap = (inner) => kho('loaded', 'control', true, inner, { control: state === 'empty' ? 0 : sessions.filter((r) => OPEN.includes(r.status)).length });
  const start = (ic, tone, title, desc, action) => wrap(`<section class="t7hw-card t7hw1-start"><span class="t7hw-ic${tone ? ` t7hw-ic--${tone}` : ''}">${icon(ic)}</span><div><h2>${esc(title)}</h2><p>${esc(desc)}</p>${action}</div></section>`);
  if (state === 'empty') return start('listCheck', '', 'Chưa có phiên kiểm kê', 'Tạo phiên để đếm toàn kho hoặc một nhóm hàng.', addBtn());
  if (state === 'error') return start('error', 'danger', 'Không tải được danh sách kiểm kê', 'Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại mạng.', button('Thử lại', { variant: 'secondary' }));
  const tool = (query) => `<div class="t7k-tool">${search(query)}${addBtn()}</div>`;
  if (state === 'loading') {
    const sk = `<tr>${[110, 120, 90, 80, 80, 70, 90].map((w) => `<td>${skeleton(14, { radius: 4, w: `${w}px` })}</td>`).join('')}</tr>`;
    return wrap(`<section class="t7hw-card">${tool('')}<table class="t7sw-table t7sl-table">${head}<tbody>${sk.repeat(5)}</tbody></table></section>`);
  }
  const query = { 'filter-counting': 'Bảo', 'filter-empty': 'KK-2610' }[state] || '';
  const rows = query ? sessions.filter((r) => `${r.code} ${r.scope} ${r.counter}`.toLowerCase().includes(query.toLowerCase())) : sessions;
  const body = rows.length
    ? `<table class="t7sw-table t7sl-table">${head}<tbody>${group('Cần làm', rows.filter((r) => OPEN.includes(r.status)))}${group('Đã kết thúc', rows.filter((r) => !OPEN.includes(r.status)))}</tbody></table>
      <footer class="t7sw-foot">${query ? `Hiển thị ${rows.length} / ${sessions.length} phiên` : 'Phiên đã kết thúc giữ 12 tháng gần nhất'}</footer>`
    : `<div class="t7sw-none"><b>Không tìm thấy phiên kiểm kê</b><span>Thử từ khóa khác.</span>${button('Xóa tìm kiếm', { variant: 'secondary' })}</div>`;
  return wrap(`<section class="t7hw-card">${tool(query)}${body}</section>`);
}
