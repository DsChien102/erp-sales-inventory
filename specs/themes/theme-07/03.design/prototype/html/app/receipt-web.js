// SCR-007 Phiếu nhận hàng — bản web (≥ 1024), chốt Impeccable Live 2026-12-02 (PA3 "Cột nhà cung cấp bên trái"). iPhone giữ receipt.js.
// Là tab "Nhận hàng" của trang Kho web (hub-web.js kho()): bấm tab hiện thẳng danh sách, không có bước bấm thêm.
// Thẻ chia hai: cột trái 240 "Nhà cung cấp" (Tất cả NCC + từng NCC kèm số phiếu, bấm để lọc — thay dropdown "Tất cả NCC" của Flutter);
// phải: hàng công cụ ô tìm + nút chính DUY NHẤT "+ Lập phiếu nhận" (bỏ nút "+ Nhận hàng" đầu trang Kho, nút nhỏ app bar và nút nổi trùng của Flutter);
// bảng Số phiếu (tên NCC nhỏ bên dưới) · Ngày nhận · Dòng / Lô · Người nhận · Tổng giá gốc · ›; bấm dòng mở chi tiết phiếu (SCR-010).
import { button, esc, icon, skeleton } from './ds.js';
import { kho } from './hub-web.js';
import { RECEIPTS, SUPPLIERS } from './receipt.js';

const vnd = (n) => `${Math.round(n).toLocaleString('de-DE')} đ`;
const addBtn = () => button('Lập phiếu nhận').replace('<span>Lập phiếu nhận</span>', `${icon('plus')}<span>Lập phiếu nhận</span>`);
const search = (value = '') => `<label class="t7hw-search t7rl-search">${icon('search')}<input type="search" value="${esc(value)}" placeholder="Tìm theo số phiếu, chứng từ, NCC...">${value ? `<button type="button" class="t7sw-x" aria-label="Xóa tìm kiếm">${icon('close')}</button>` : '<kbd>/</kbd>'}</label>`;
const head = '<thead><tr><th>Số phiếu</th><th>Ngày nhận</th><th class="is-num">Dòng / Lô</th><th>Người nhận</th><th class="is-num">Tổng giá gốc</th><th></th></tr></thead>';

/** Cột NCC: Tất cả + từng NCC (số phiếu); sel = id NCC đang lọc hoặc null. */
function side(sel) {
  const n = (s) => RECEIPTS.filter((r) => r.supplier === s.name).length;
  const item = (label, count, on) => `<a class="${on ? 'is-on' : ''}"${on ? ' aria-current="true"' : ''}><span>${esc(label)}</span><em>${count}</em></a>`;
  return `<nav class="t7rl-side" aria-label="Lọc theo nhà cung cấp"><p>Nhà cung cấp</p>${item('Tất cả NCC', RECEIPTS.length, !sel)}${SUPPLIERS.map((s) => item(s.name, n(s), s.id === sel)).join('')}</nav>`;
}
const row = (r) => `<tr><td><span class="t7rl-no"><b class="t7-mono">${esc(r.no)}</b><small>${esc(r.supplier)}</small></span></td><td><span class="t7-mono">${esc(r.date)}</span></td><td class="is-num"><span class="t7-mono">${r.lines} / ${r.lots}</span></td><td>${esc(r.by)}</td><td class="is-num"><b class="t7-mono">${vnd(r.total)}</b></td><td class="t7sw-chev">${icon('chevronRight')}</td></tr>`;

/** state: loaded | supplier | search | no-result | empty | loading | error (như receiptListPage). */
export function webReceiptListPage(state, { staff = false } = {}) {
  const wrap = (inner) => kho(staff ? 'staff' : 'loaded', 'movement', !staff, inner);
  const start = (ic, tone, title, desc, action) => wrap(`<section class="t7hw-card t7hw1-start"><span class="t7hw-ic${tone ? ` t7hw-ic--${tone}` : ''}">${icon(ic)}</span><div><h2>${esc(title)}</h2>${desc ? `<p>${esc(desc)}</p>` : ''}${action}</div></section>`);
  if (state === 'empty') return start('inbox', '', 'Chưa có phiếu nhận hàng nào.', '', addBtn());
  if (state === 'error') return start('error', 'danger', 'Không tải được danh sách phiếu nhận.', 'Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại mạng.', button('Thử lại', { variant: 'secondary' }));
  const card = (sel, query, body) => wrap(`<section class="t7hw-card t7rl-split">${side(sel)}<div class="t7rl-main"><div class="t7k-tool">${search(query)}${addBtn()}</div>${body}</div></section>`);
  if (state === 'loading') {
    const sk = `<tr>${[120, 80, 50, 100, 90, 0].map((w) => `<td>${w ? skeleton(14, { radius: 4, w: `${w}px` }) : ''}</td>`).join('')}</tr>`;
    return wrap(`<section class="t7hw-card"><div class="t7k-tool">${search()}${addBtn()}</div><table class="t7sw-table t7rl-table">${head}<tbody>${sk.repeat(5)}</tbody></table></section>`);
  }
  const sup = state === 'supplier' ? SUPPLIERS[0] : null;
  const query = { search: '1128', 'no-result': 'xyz' }[state] || '';
  let rows = RECEIPTS;
  if (sup) rows = rows.filter((r) => r.supplier === sup.name);
  if (query) rows = rows.filter((r) => `${r.no} ${r.supplier}`.toLowerCase().includes(query));
  const body = rows.length
    ? `<table class="t7sw-table t7sw-table--click t7rl-table">${head}<tbody>${rows.map(row).join('')}</tbody></table><footer class="t7sw-foot">Hiển thị ${rows.length} / ${RECEIPTS.length} phiếu nhận</footer>`
    : `<div class="t7sw-none"><b>Không tìm thấy phiếu nhận phù hợp.</b><span></span>${button('Xóa tìm kiếm và bộ lọc', { variant: 'secondary' })}</div>`;
  return card(sup?.id || null, query, body);
}
