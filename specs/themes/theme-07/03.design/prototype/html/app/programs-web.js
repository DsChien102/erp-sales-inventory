// P1 Chương trình NCC — bản web (≥ 1024), chốt Impeccable Live 2026-12-02 (PA1 "Một thẻ bảng"). iPhone giữ supplier.js.
// Trang toàn màn "‹ Kho · Giá trị kho" (mở từ "Xem tất cả" ở thẻ Chương trình của tab Giá trị kho): tiêu đề "Chương trình nhà cung cấp" + dòng phụ | nút chính "+ Tạo chương trình".
// Một thẻ: hàng 1 = ô tìm · nút thả xuống NCC ▾ · Sản phẩm ▾ (web không sheet — danh sách thả xuống); hàng 2 = nhóm nút viên trạng thái Tất cả · Đang chạy · Đạt mốc ·
// Đã ghi nhận · Kết thúc (web mặc định Tất cả). Bảng Chương trình (NCC dưới) · Loại · Ưu đãi / tiến độ · Thời gian · Trạng thái · nút làm ngay
// (Đạt mốc → "Ghi nhận" phụ; còn lại "Xem" chữ). Cột Thời gian và nút làm ngay là thêm cho web (Flutter chưa có).
import { badge, button, esc, icon, skeleton } from './ds.js';
import { seg } from './hub-web.js';
import { byId } from './data.js';
import { KIND_SHORT, PROGRAMS, STATUS, SUPPLIERS, formatProgramQuantity, programSummary } from './supplier.js';

const crumb = `<a class="t7rn-crumb">${icon('chevronLeft')}Kho · Giá trị kho</a>`;
const plus = (l, opt = {}) => button(l, opt).replace(`<span>${l}</span>`, `${icon('plus')}<span>${l}</span>`);
const page = (body, { create = true, sub = `${PROGRAMS.length} chương trình · chiết khấu và ưu đãi từ nhà cung cấp` } = {}) => `<div class="t7hw-page t7rn"><div class="t7rn-wrap t7rn-wrap--wide"><header class="t7rn-head"><div>${crumb}<h1>Chương trình nhà cung cấp</h1>${sub ? `<p class="t7cr-sub">${esc(sub)}</p>` : ''}</div>${create ? plus('Tạo chương trình') : ''}</header>${body}</div></div>`;
const offer = (p) => (p.kind === 'REBATE'
  ? `<span class="t7vl-prog"><i><b style="width:${Math.round(Math.min(1, p.progress / p.target) * 100)}%"></b></i><small class="t7-mono">${formatProgramQuantity(p.progress)} / ${formatProgramQuantity(p.target)} ${esc(p.uom)}</small></span>`
  : `<small class="t7vl-s">${esc(programSummary(p))}</small>`);
const time = (p) => `<span class="t7-mono">${esc(p.start)}</span><small class="t7vl-s">${p.ended ? `đến ${esc(p.ended)}` : 'không thời hạn'}</small>`;
const act = (p) => (p.status === 'REACHED' ? button('Ghi nhận', { variant: 'secondary', size: 'small' }) : button('Xem', { variant: 'tertiary', size: 'small' }));
const row = (p) => `<tr><td><b class="t7vl-b">${esc(p.name)}</b><small class="t7vl-s">${esc(SUPPLIERS[p.sup])}</small></td><td><span class="t7vl-s2">${KIND_SHORT[p.kind]}</span></td><td>${offer(p)}</td><td>${time(p)}</td><td>${badge(STATUS[p.status][0], { tone: STATUS[p.status][1] })}</td><td class="t7sl-act">${act(p)}</td></tr>`;
const head = '<thead><tr><th>Chương trình</th><th>Loại</th><th>Ưu đãi / tiến độ</th><th>Thời gian</th><th>Trạng thái</th><th></th></tr></thead>';
const dd = (label, on = false, menu = '') => `<span class="t7pg-ddw"><button type="button" class="t7pg-dd${on ? ' is-on' : ''}">${esc(label)}${icon('chevronDown')}</button>${menu}</span>`;
const menu = (items, sel, searchPh) => `<ul class="t7ln4-dd t7pg-menu">${searchPh ? `<li class="t7pg-ms"><label class="t7hw-search">${icon('search')}<input type="search" placeholder="${esc(searchPh)}"></label></li>` : ''}${items.map(([n, s]) => `<li class="${n === sel ? 'is-sel' : ''}"><b>${esc(n)}</b>${s ? `<small>${esc(s)}</small>` : ''}${n === sel ? icon('check') : ''}</li>`).join('')}</ul>`;

/** state: active | reached | supplier-filter | filter-empty | empty | supplier-sheet | product-sheet | loading | error */
export function webProgramsPage(state) {
  const center = (ic, tone, t, d, a) => `<section class="t7hw-card"><div class="t7sd-center"><span class="t7hw-ic${tone ? ` t7hw-ic--${tone}` : ''}">${icon(ic)}</span><b>${esc(t)}</b><p>${esc(d)}</p>${a}</div></section>`;
  if (state === 'empty') return page(center('coins', '', 'Chưa có chương trình nhà cung cấp', 'Tạo chương trình để theo dõi chiết khấu, giảm giá theo bậc hoặc mua X tặng Y.', plus('Tạo chương trình')), { create: false, sub: '' });
  if (state === 'error') return page(center('error', 'danger', 'Không tải được danh sách', 'Kiểm tra kết nối rồi thử lại.', button('Thử lại', { variant: 'secondary' })), { create: false, sub: '' });
  const sup = { 'supplier-filter': 'pn', 'filter-empty': 'vm' }[state];
  const status = state === 'reached' ? 'REACHED' : null;
  let list = sup ? PROGRAMS.filter((p) => p.sup === sup) : PROGRAMS;
  const n = (s) => list.filter((p) => p.status === s).length;
  const statusSeg = seg([['Tất cả', list.length, !status], ['Đang chạy', n('ACTIVE'), false], ['Đạt mốc', n('REACHED'), status === 'REACHED'], ['Đã ghi nhận', n('RECORDED'), false], ['Kết thúc', n('ENDED'), false]]);
  if (status) list = list.filter((p) => p.status === status);
  const supMenu = state === 'supplier-sheet' ? menu([['Tất cả'], ...Object.values(SUPPLIERS).map((s) => [s])], 'Tất cả', 'Tìm nhà cung cấp') : '';
  const prodIds = [...new Set(PROGRAMS.flatMap((p) => p.products))];
  const prodMenu = state === 'product-sheet' ? menu([['Tất cả'], ...prodIds.map((id) => { const p = byId(id); return [p.name, `${p.code} · ${p.uom}`]; })], 'Tất cả', 'Tìm sản phẩm') : '';
  const tool = `<div class="t7k-tool"><div class="t7sl-left"><label class="t7hw-search t7sl-search">${icon('search')}<input type="search" placeholder="Tìm tên chương trình"><kbd>/</kbd></label>
    ${dd(sup ? `NCC: ${SUPPLIERS[sup]}` : 'NCC: Tất cả', !!sup, supMenu)}${dd('Sản phẩm: Tất cả', false, prodMenu)}</div>${sup ? `<a class="t7hw-link">Xóa bộ lọc</a>` : ''}</div><div class="t7k-tool t7pg-tool2">${statusSeg}</div>`;
  let body;
  if (state === 'loading') body = `<table class="t7sw-table t7vl-table">${head}<tbody>${`<tr>${[220, 90, 140, 90, 80, 60].map((w) => `<td>${skeleton(14, { radius: 4, w: `${w}px` })}</td>`).join('')}</tr>`.repeat(5)}</tbody></table>`;
  else if (!list.length) body = `<div class="t7sw-none"><b>Không có chương trình phù hợp</b><span>Thử bộ lọc khác.</span>${button('Xóa bộ lọc', { variant: 'secondary' })}</div>`;
  else body = `<table class="t7sw-table t7sw-table--click t7vl-table">${head}<tbody>${list.map(row).join('')}</tbody></table>`;
  return page(`<section class="t7hw-card t7pg-card">${tool}${body}</section>`, { create: state !== 'loading' });
}
